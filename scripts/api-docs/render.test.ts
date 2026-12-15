import assert from 'node:assert/strict';
import { execFileSync, spawnSync } from 'node:child_process';
import { lstat, mkdir, mkdtemp, readFile, realpath, rm, symlink, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { after, test } from 'node:test';
import { createParser } from './grammar.ts';
import { extract } from './extract.ts';
import { applyPolicy } from './policy.ts';
import { render, syncPages, validateOutput } from './render.ts';

const parser = await createParser();
const temporary = await realpath(await mkdtemp(join(tmpdir(), 'pandatrack-api-docs-')));
after(async () => { parser.delete(); await rm(temporary, { recursive: true, force: true }); });
const source = {
  path: 'Chronos/Models/A+Type.swift',
  text: `
/// A box of values.
struct Box {
  /// Loads an integer.
  func load(_ value: Int) -> Int { value }
  /// Loads a string.
  func load(_ value: String) -> String { value }
}
/// Extension documentation is optional.
extension Box where Value: Equatable {
  /// Compares the values.
  func same() -> Bool { true }
}
`,
};
const pages = () => render(applyPolicy(extract(parser, [source])));

test('deterministic Markdown contains documentation, signatures, contexts and relative source links', () => {
  const first = pages();
  assert.deepEqual(first, pages());
  assert.deepEqual([...first.keys()], ['Chronos/Models/A+Type.md', 'index.md']);
  const text = first.get('Chronos/Models/A+Type.md')!;
  assert.match(text, /A box of values\./);
  assert.match(text, /func load\(_ value: Int\) -> Int\n```/);
  assert.doesNotMatch(text, /\{ value \}|\{ true \}/);
  assert.match(text, /\.\.\/\.\.\/\.\.\/\.\.\/Chronos\/Models\/A%2BType.swift#L7/);
  assert.match(text, /extension Box where Value: Equatable/);
  const anchors = [...text.matchAll(/<a id="([^"]+)"><\/a>/g)].map(match => match[1]);
  assert.equal(new Set(anchors).size, 4);
  assert.equal(anchors.filter(anchor => anchor.startsWith('box-load-')).length, 2);
  assert.match(first.get('index.md')!, /Chronos\/Models\/A%2BType.md/);
  assert.doesNotMatch(text, /\/tmp\//);
});

test('files containing only previews or inherited members do not produce empty pages', () => {
  const inventory = applyPolicy(extract(parser, [{ path: 'Chronos/Previews.swift', text: `
struct Preview: PreviewProvider { static var previews: some View { EmptyView() } }
extension String: Identifiable { var id: String { self } }
` }]));
  assert.deepEqual([...render(inventory).keys()], ['index.md']);
});

test('identical declarations in conditional branches still receive unique anchors', () => {
  const text = render(applyPolicy(extract(parser, [{ path: 'Chronos/Conditional.swift', text: `
#if DEBUG
/// Debug implementation.
func run() {}
#else
/// Release implementation.
func run() {}
#endif
` }]))).get('Chronos/Conditional.md')!;
  const anchors = [...text.matchAll(/<a id="([^"]+)"><\/a>/g)].map(match => match[1]);
  assert.equal(anchors.length, 2);
  assert.notEqual(anchors[0], anchors[1]);
});

test('check never creates, rewrites or deletes pages; generation removes stale pages', async () => {
  const output = join(temporary, 'sync');
  assert.equal((await syncPages(pages(), output, true)).length, 2);
  await assert.rejects(lstat(output), { code: 'ENOENT' });
  await syncPages(pages(), output, false);
  assert.deepEqual(await syncPages(pages(), output, true), []);
  const path = join(output, 'Chronos/Models/A+Type.md');
  const original = await readFile(path, 'utf8');
  const stale = join(output, 'stale.md');
  await writeFile(stale, original);
  await writeFile(path, `${original}\nOutdated.\n`);
  const before = await lstat(path);
  const changes = await syncPages(pages(), output, true);
  assert.deepEqual(changes, ['outdated page: Chronos/Models/A+Type.md', 'stale page: stale.md']);
  assert.equal(await readFile(path, 'utf8'), `${original}\nOutdated.\n`);
  assert.equal((await lstat(path)).mtimeMs, before.mtimeMs);
  assert.equal(await readFile(stale, 'utf8'), original);
  await syncPages(pages(), output, false);
  assert.equal(await readFile(path, 'utf8'), original);
  await assert.rejects(lstat(stale), { code: 'ENOENT' });
  const unchanged = await lstat(path);
  await syncPages(pages(), output, false);
  assert.equal((await lstat(path)).mtimeMs, unchanged.mtimeMs);
});

test('output safeguards reject unsafe destinations, symlinks and unowned Markdown', async () => {
  const root = join(temporary, 'safe-root');
  await mkdir(root);
  await assert.rejects(validateOutput(root, root), /Unsafe output/);
  await assert.rejects(validateOutput(root, join(root, 'Chronos')), /Unsafe output/);
  await assert.rejects(validateOutput(root, '/'), /Unsafe output/);
  await validateOutput(root, join(root, 'docs/api'));
  const foreign = join(temporary, 'foreign');
  await mkdir(foreign);
  await writeFile(join(foreign, 'index.md'), 'Handwritten page\n');
  await assert.rejects(syncPages(pages(), foreign, false), /non-generated Markdown/);
  assert.equal(await readFile(join(foreign, 'index.md'), 'utf8'), 'Handwritten page\n');
  const link = join(temporary, 'link');
  await symlink(foreign, link);
  await assert.rejects(validateOutput(root, link), /not a regular directory/);
  const nestedLink = join(temporary, 'nested-link');
  await mkdir(nestedLink);
  await symlink(foreign, join(nestedLink, 'Chronos'));
  await assert.rejects(syncPages(pages(), nestedLink, false), /output symlink/);
  // macOS exposes /tmp and /var through symlinked parents.
  const systemAlias = join(temporary, 'system-alias');
  await symlink(foreign, systemAlias);
  await validateOutput(root, join(systemAlias, 'new-output'));
  const codeAlias = join(temporary, 'code-alias');
  await symlink(root, codeAlias);
  await assert.rejects(validateOutput(root, join(codeAlias, 'Chronos')), /Unsafe output/);
});

test('CLI inventories before validating, checks read-only, and supports --out staged output', async () => {
  const root = join(temporary, 'fixture-repo');
  await mkdir(join(root, 'Chronos'), { recursive: true });
  execFileSync('git', ['init', '-q', root]);
  const file = join(root, 'Chronos', 'Fixture.swift');
  await writeFile(file, 'struct First {}\nstruct Second {}\n');
  execFileSync('git', ['add', 'Chronos/Fixture.swift'], { cwd: root });
  const cli = fileURLToPath(new URL('./cli.ts', import.meta.url));
  const invoke = (...args: string[]) => spawnSync(process.execPath, [cli, ...args], { cwd: root, encoding: 'utf8' });
  const inventory = invoke('--inventory');
  assert.equal(inventory.status, 0, inventory.stderr);
  assert.deepEqual(JSON.parse(inventory.stdout).missing.map((item: { qualified: string }) => item.qualified), ['First', 'Second']);
  const failedGeneration = invoke();
  assert.equal(failedGeneration.status, 1);
  assert.match(failedGeneration.stderr, /Chronos\/Fixture.swift:1: First/);
  assert.match(failedGeneration.stderr, /Chronos\/Fixture.swift:2: Second/);
  await assert.rejects(lstat(join(root, 'docs')), { code: 'ENOENT' });
  const failedCheck = invoke('--check');
  assert.equal(failedCheck.status, 1);
  await assert.rejects(lstat(join(root, 'docs')), { code: 'ENOENT' });
  await writeFile(file, '/// First type.\nstruct First {}\n/// Second type.\nstruct Second {}\n');
  assert.equal(invoke('--check').status, 1);
  await assert.rejects(lstat(join(root, 'docs')), { code: 'ENOENT' });
  const generated = invoke();
  assert.equal(generated.status, 0, generated.stderr);
  assert.equal(invoke('--check').status, 0);
  const staged = join(temporary, 'staged');
  const external = invoke('--out', staged);
  assert.equal(external.status, 0, external.stderr);
  assert.equal(await readFile(join(staged, 'Chronos/Fixture.md'), 'utf8'), await readFile(join(root, 'docs/api/Chronos/Fixture.md'), 'utf8'));
  assert.equal(invoke('--check', '--out', staged).status, 0);
  assert.equal(invoke('--out').status, 1);
  assert.equal(invoke('--inventory', '--check').status, 1);
  assert.equal(invoke('--surprise').status, 1);
});
