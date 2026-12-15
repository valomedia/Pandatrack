import assert from 'node:assert/strict';
import { execFileSync, spawn, spawnSync } from 'node:child_process';
import { chmod, cp, lstat, mkdir, mkdtemp, readFile, readdir, readlink, realpath, rm, symlink, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import { setTimeout as delay } from 'node:timers/promises';
import { fileURLToPath } from 'node:url';
import { test } from 'node:test';
import type { TestContext } from 'node:test';

const project = fileURLToPath(new URL('../../', import.meta.url));
const sourcePath = 'Chronos/Fixture.swift';
const pagePath = 'docs/api/Chronos/Fixture.md';
const documented = (summary: string) => `/// ${summary}\nstruct Fixture {}\n`;
const gitEnvironment = execFileSync('git', ['rev-parse', '--local-env-vars'], { cwd: project, encoding: 'utf8' }).trim().split('\n');

async function fixture(t: TestContext) {
  const temporary = await realpath(await mkdtemp(join(tmpdir(), 'pandatrack-hook-test-')));
  t.after(async () => { await rm(temporary, { recursive: true, force: true }); });
  const root = join(temporary, 'repo');
  const scratch = join(temporary, 'scratch');
  await mkdir(root);
  await mkdir(scratch);
  const env: NodeJS.ProcessEnv = { ...process.env };
  for (const key of gitEnvironment) delete env[key];
  Object.assign(env, {
    GIT_CONFIG_GLOBAL: '/dev/null', GIT_CONFIG_NOSYSTEM: '1',
    GIT_AUTHOR_NAME: 'Hook Test', GIT_AUTHOR_EMAIL: 'hook@example.invalid',
    GIT_COMMITTER_NAME: 'Hook Test', GIT_COMMITTER_EMAIL: 'hook@example.invalid',
    GIT_TERMINAL_PROMPT: '0', TMPDIR: scratch,
  });
  const run = (command: string, args: string[] = []) => spawnSync(command, args, { cwd: root, env, encoding: 'utf8', timeout: 30_000 });
  const git = (...args: string[]) => {
    const result = run('git', args);
    assert.equal(result.status, 0, `${args.join(' ')}\n${result.stderr}\n${result.error ?? ''}`);
    return result.stdout;
  };
  const put = async (path: string, text: string) => {
    await mkdir(dirname(join(root, path)), { recursive: true });
    await writeFile(join(root, path), text);
  };
  git('init', '-q');
  git('config', 'commit.gpgSign', 'false');
  for (const path of ['package.json', 'package-lock.json', 'scripts/api-docs', '.githooks', 'scripts/install-hooks.sh']) {
    await mkdir(dirname(join(root, path)), { recursive: true });
    await cp(join(project, path), join(root, path), { recursive: true });
  }
  await symlink(join(project, 'node_modules'), join(root, 'node_modules'), 'dir');
  await put('.gitignore', 'node_modules\n');
  await put(sourcePath, documented('The staged fixture.'));
  git('add', '--all');
  const hook = () => run('./.githooks/pre-commit');
  const install = () => run('./scripts/install-hooks.sh');
  const read = (path: string) => readFile(join(root, path), 'utf8');
  const staged = (path: string) => git('show', `:${path}`);
  const success = (result: ReturnType<typeof run>) => assert.equal(result.status, 0, `${result.stdout}\n${result.stderr}\n${result.error ?? ''}`);
  const cleanScratch = async () => assert.deepEqual(await readdir(scratch), [], 'hook snapshots must be removed');
  return { root, temporary, env, run, git, put, hook, install, read, staged, success, cleanScratch };
}

type Fixture = Awaited<ReturnType<typeof fixture>>;

/** Capture index bytes and all working files without refreshing Git's index. */
async function state(repo: Fixture) {
  const files: Record<string, unknown> = {};
  async function walk(directory: string, prefix = ''): Promise<void> {
    for (const entry of await readdir(directory, { withFileTypes: true })) {
      if (!prefix && ['.git', 'node_modules'].includes(entry.name)) continue;
      const path = join(directory, entry.name);
      const name = `${prefix}${entry.name}`;
      if (entry.isDirectory()) await walk(path, `${name}/`);
      else if (entry.isSymbolicLink()) files[name] = { link: await readlink(path) };
      else files[name] = { bytes: await readFile(path), mode: (await lstat(path)).mode };
    }
  }
  await walk(repo.root);
  const index = repo.git('rev-parse', '--path-format=absolute', '--git-path', 'index').trim();
  return { index: await readFile(index), files };
}

test('initial commit generates and stages docs, and hook installation is explicit and idempotent', async t => {
  const repo = await fixture(t);
  repo.success(repo.install());
  repo.success(repo.install());
  assert.equal(repo.git('config', '--get', 'core.hooksPath').trim(), '.githooks');
  repo.git('commit', '-qm', 'Initial fixture');
  assert.match(repo.git('show', `HEAD:${pagePath}`), /The staged fixture\./);
  assert.equal(await repo.read(pagePath), repo.git('show', `HEAD:${pagePath}`));
  assert.equal(repo.git('status', '--porcelain'), '');
  await repo.cleanScratch();
});

test('strict staged coverage failure leaves index bytes and the working tree unchanged', async t => {
  const repo = await fixture(t);
  repo.success(repo.hook());
  await repo.put(sourcePath, 'struct MissingDocumentation {}\n');
  repo.git('add', sourcePath);
  // A worktree-only fix must not hide the staged coverage failure.
  await repo.put(sourcePath, '/// Not staged.\nstruct MissingDocumentation {}\n');
  const before = await state(repo);
  const result = repo.hook();
  assert.equal(result.status, 1);
  assert.match(result.stderr, /Chronos\/Fixture.swift:1: MissingDocumentation/);
  assert.deepEqual(await state(repo), before);
  await repo.cleanScratch();
});

test('partial staging uses staged tooling and sources, without leaking untracked or intent-to-add sources', async t => {
  const repo = await fixture(t);
  await repo.put('unrelated.txt', 'staged unrelated content\n');
  repo.git('add', 'unrelated.txt');
  await repo.put('unrelated.txt', 'unstaged unrelated content\n');
  await repo.put(sourcePath, `${documented('UNSTAGED_SECRET')}struct Undocumented {}\n`);
  await repo.put('Chronos/Untracked.swift', 'struct UNTRACKED_SECRET {}\n');
  await repo.put('Chronos/Intent.swift', 'struct INTENT_TO_ADD_SECRET {}\n');
  repo.git('add', '--intent-to-add', 'Chronos/Intent.swift');
  const intentBefore = repo.git('ls-files', '--stage', '--debug', '--', 'Chronos/Intent.swift');
  // If the worktree generator is used, this commit fails instead of generating.
  await repo.put('scripts/api-docs/cli.ts', 'throw new Error("WORKTREE_GENERATOR_USED");\n');
  const workingSource = await repo.read(sourcePath);
  const manifest = JSON.parse(await repo.read('package.json'));
  manifest.scripts.predocs = 'node -e "process.exit(99)"';
  manifest.scripts.postdocs = 'node -e "process.exit(99)"';
  await repo.put('package.json', `${JSON.stringify(manifest)}\n`);
  repo.git('add', 'package.json');
  repo.success(repo.hook());
  assert.match(repo.staged(pagePath), /The staged fixture\./);
  assert.doesNotMatch(repo.staged('docs/api/index.md') + repo.staged(pagePath), /UNSTAGED_SECRET|UNTRACKED_SECRET|INTENT_TO_ADD_SECRET/);
  assert.equal(repo.staged(sourcePath), documented('The staged fixture.'));
  assert.equal(await repo.read(sourcePath), workingSource);
  assert.equal(repo.staged('unrelated.txt'), 'staged unrelated content\n');
  assert.equal(await repo.read('unrelated.txt'), 'unstaged unrelated content\n');
  assert.equal(repo.git('ls-files', '--stage', '--debug', '--', 'Chronos/Intent.swift'), intentBefore);
  assert.equal(repo.git('ls-files', '--', 'Chronos/Untracked.swift'), '');
  assert.equal(await repo.read('scripts/api-docs/cli.ts'), 'throw new Error("WORKTREE_GENERATOR_USED");\n');
  await repo.cleanScratch();
});

test('dirty documentation is preserved while the staged pages are regenerated', async t => {
  for (const kind of ['tracked', 'untracked', 'ignored'] as const) {
    await t.test(kind, async t => {
      const repo = await fixture(t);
      repo.success(repo.hook());
      if (kind === 'tracked') await repo.put(pagePath, 'My unfinished documentation edit.\n');
      else {
        if (kind === 'ignored') {
          await repo.put('.gitignore', 'node_modules\ndocs/api/notes.md\n');
          repo.git('add', '.gitignore');
        }
        await repo.put('docs/api/notes.md', 'My local documentation notes.\n');
      }
      const before = await state(repo);
      await repo.put(sourcePath, documented('Updated staged documentation.'));
      repo.git('add', sourcePath);
      repo.success(repo.hook());
      assert.match(repo.staged(pagePath), /Updated staged documentation\./);
      const after = await state(repo);
      const docs = (files: Record<string, unknown>) => Object.fromEntries(Object.entries(files).filter(([path]) => path.startsWith('docs/')));
      assert.deepEqual(docs(after.files), docs(before.files));
      assert.equal(repo.git('ls-files', '--', 'docs/api/notes.md'), '');
      await repo.cleanScratch();
    });
  }
});

test('documentation saves during publication skip the working-copy refresh without losing edits', async t => {
  for (const timing of ['copy', 'before rename', 'after rename'] as const) {
    for (const kind of ['tracked', 'untracked', 'ignored'] as const) {
      await t.test(`${kind}, ${timing}`, async t => {
        const repo = await fixture(t);
        repo.success(repo.hook());
        const original = await repo.read(pagePath);
        const editedPath = kind === 'tracked' ? pagePath : 'docs/api/notes.md';
        const saved = 'Documentation saved while the hook was publishing.\n';
        if (kind === 'ignored') {
          await repo.put('.gitignore', 'node_modules\ndocs/api/notes.md\n');
          repo.git('add', '.gitignore');
        }
        await repo.put(sourcePath, documented('Regenerated despite a concurrent save.'));
        repo.git('add', sourcePath);

        // Intercept filesystem operations rather than using timing-dependent sleeps.
        const command = timing === 'copy' ? 'cp' : 'mv';
        const executable = execFileSync('sh', ['-c', `command -v ${command}`], { encoding: 'utf8' }).trim();
        const bin = join(repo.temporary, 'bin');
        await mkdir(bin);
        await writeFile(join(bin, command), `#!/bin/sh
set -eu
if ${timing === 'copy' ? '[ "$1" = -R ]' : '[ "$1" = -- ] && [ "$2" = "$PWD/docs/api" ]'}; then
    ${timing === 'after rename' ? '"$HOOK_TEST_COMMAND" "$@"' : ':'}
    printf '%s' "$HOOK_TEST_SAVE" > ${timing === 'after rename' ? '"$3/$HOOK_TEST_RELATIVE_PATH"' : '"$PWD/$HOOK_TEST_EDITED_PATH"'}
    : > "$HOOK_TEST_MARKER"
    ${timing === 'after rename' ? 'exit 0' : ':'}
fi
exec "$HOOK_TEST_COMMAND" "$@"
`);
        await chmod(join(bin, command), 0o755);
        const marker = join(repo.temporary, 'saved');
        Object.assign(repo.env, {
          PATH: `${bin}:${repo.env.PATH}`, HOOK_TEST_COMMAND: executable,
          HOOK_TEST_SAVE: saved, HOOK_TEST_EDITED_PATH: editedPath,
          HOOK_TEST_RELATIVE_PATH: editedPath.slice('docs/api/'.length), HOOK_TEST_MARKER: marker,
        });
        repo.success(repo.hook());
        assert.equal(await readFile(marker, 'utf8'), '', 'the save barrier must have run');
        assert.match(repo.staged(pagePath), /Regenerated despite a concurrent save\./);
        assert.equal(await repo.read(editedPath), saved);
        if (kind !== 'tracked') assert.equal(await repo.read(pagePath), original, 'skip the entire working-copy refresh');
        assert.equal(repo.git('ls-files', '--', 'docs/api/notes.md'), '');
        assert.deepEqual(await readdir(join(repo.root, 'docs')), ['api']);
        await repo.cleanScratch();
      });
    }
  }
});

test('publication cleanup preserves late saves and restores working docs on failure', async t => {
  for (const mode of ['backup save', 'failed publication', 'failed publication with save'] as const) {
    await t.test(mode, async t => {
      const repo = await fixture(t);
      repo.success(repo.hook());
      const original = await repo.read(pagePath);
      await repo.put(sourcePath, documented('Ready for publication.'));
      repo.git('add', sourcePath);
      const before = await state(repo);
      const bin = join(repo.temporary, 'bin');
      await mkdir(bin);
      const executable = execFileSync('sh', ['-c', 'command -v mv'], { encoding: 'utf8' }).trim();
      await writeFile(join(bin, 'mv'), `#!/bin/sh
set -eu
if [ "$1" = -- ] && [ "$2" = "$PWD/.git/index.lock" ]; then
    case "$HOOK_TEST_MODE" in
        'backup save')
            backup=$(find "$PWD/docs" -type d -path '*/old/docs/api')
            printf '%s' "$HOOK_TEST_SAVE" > "$backup/Chronos/Fixture.md"
            ;;
        'failed publication with save')
            printf '%s' "$HOOK_TEST_SAVE" > "$PWD/docs/api/Chronos/Fixture.md"
            exit 1
            ;;
        'failed publication') exit 1 ;;
    esac
fi
exec "$HOOK_TEST_COMMAND" "$@"
`);
      await chmod(join(bin, 'mv'), 0o755);
      const saved = 'An editor saved during index publication.\n';
      Object.assign(repo.env, {
        PATH: `${bin}:${repo.env.PATH}`, HOOK_TEST_COMMAND: executable,
        HOOK_TEST_MODE: mode, HOOK_TEST_SAVE: saved,
      });
      const result = repo.hook();
      if (mode === 'backup save') {
        repo.success(result);
        assert.match(repo.staged(pagePath), /Ready for publication\./);
        assert.equal(await repo.read(pagePath), repo.staged(pagePath));
      } else {
        assert.equal(result.status, 1, result.stderr);
        assert.deepEqual((await state(repo)).index, before.index);
        assert.equal(repo.staged(pagePath), original);
        assert.equal(await repo.read(pagePath), original);
      }
      const backups = (await readdir(join(repo.root, 'docs'))).filter(path => path.startsWith('.api-docs.'));
      if (mode === 'failed publication') {
        assert.deepEqual(backups, []);
        assert.deepEqual(await state(repo), before);
      } else {
        assert.equal(backups.length, 1);
        const backup = join(repo.root, 'docs', backups[0]!);
        assert.ok(result.stderr.includes(`Concurrent documentation changes preserved in ${backup};`), result.stderr);
        const tree = mode === 'backup save' ? 'old' : 'new';
        assert.equal(await readFile(join(backup, tree, pagePath), 'utf8'), saved);
      }
      await assert.rejects(lstat(join(repo.root, '.git/index.lock')), { code: 'ENOENT' });
      await repo.cleanScratch();
    });
  }
});

test('index visibility flags cannot hide dirty docs or prevent staged regeneration', async t => {
  for (const flag of ['--assume-unchanged', '--skip-worktree']) {
    await t.test(flag, async t => {
      const repo = await fixture(t);
      repo.success(repo.hook());
      repo.git('update-index', flag, pagePath);
      await repo.put(pagePath, 'My hidden local documentation edit.\n');
      await repo.put(sourcePath, documented('Updated flagged documentation.'));
      repo.git('add', sourcePath);
      await repo.put('unrelated.txt', 'Keep this index flag.\n');
      repo.git('add', 'unrelated.txt');
      repo.git('update-index', flag, 'unrelated.txt');
      const unrelated = repo.git('ls-files', '--stage', '--debug', '--', 'unrelated.txt');
      repo.success(repo.hook());
      assert.match(repo.staged(pagePath), /Updated flagged documentation\./);
      assert.equal(await repo.read(pagePath), 'My hidden local documentation edit.\n');
      assert.equal(repo.git('ls-files', '--stage', '--debug', '--', 'unrelated.txt'), unrelated);
      await repo.cleanScratch();
    });
  }
});

test('staged source deletion removes obsolete pages from the index and clean working docs', async t => {
  const repo = await fixture(t);
  await repo.put('Chronos/Removed.swift', '/// A removed type.\nstruct Removed {}\n');
  repo.git('add', 'Chronos/Removed.swift');
  repo.success(repo.hook());
  assert.match(repo.staged('docs/api/Chronos/Removed.md'), /A removed type/);
  await rm(join(repo.root, 'Chronos/Removed.swift'));
  repo.git('add', '--update', 'Chronos/Removed.swift');
  repo.success(repo.hook());
  assert.equal(repo.git('ls-files', '--', 'docs/api/Chronos/Removed.md'), '');
  await assert.rejects(repo.read('docs/api/Chronos/Removed.md'), { code: 'ENOENT' });
  assert.doesNotMatch(repo.staged('docs/api/index.md'), /Removed/);
  assert.equal(repo.git('diff', '--name-only'), '');
  await repo.cleanScratch();
});

test('ignored new pages are committed and stale pages are removed', async t => {
  for (const ignoreFile of ['.gitignore', '.git/info/exclude']) {
    await t.test(ignoreFile, async t => {
      const repo = await fixture(t);
      repo.success(repo.install());
      repo.git('commit', '-qm', 'test: initialize fixture');
      const addedPage = 'docs/api/Chronos/Added.md';
      await repo.put(ignoreFile, `node_modules\n${addedPage}\n`);
      if (ignoreFile === '.gitignore') repo.git('add', ignoreFile);
      assert.equal(repo.git('check-ignore', '--no-index', addedPage).trim(), addedPage);
      await repo.put('Chronos/Added.swift', '/// An ignored new page.\nstruct Added {}\n');
      await rm(join(repo.root, sourcePath));
      repo.git('add', '--all', '--', 'Chronos');
      repo.git('commit', '-qm', 'test: replace documented source');
      assert.match(repo.git('show', `HEAD:${addedPage}`), /An ignored new page\./);
      assert.deepEqual(repo.git('ls-tree', '-r', '--name-only', 'HEAD', '--', 'docs/api').trim().split('\n'), [addedPage, 'docs/api/index.md']);
      assert.equal(await repo.read(addedPage), repo.git('show', `HEAD:${addedPage}`));
      await assert.rejects(repo.read(pagePath), { code: 'ENOENT' });
      assert.equal(repo.git('status', '--porcelain'), '');
      await repo.cleanScratch();
    });
  }
});

test('path-limited commits fail without changing HEAD, the actual index, or working files', async t => {
  const modes = [
    { name: 'implicit --only', args: ['--', sourcePath] },
    { name: 'explicit --only', args: ['--only', '--', sourcePath] },
    { name: 'amend --only without paths', args: ['--amend', '--only'] },
  ];
  for (const alternate of [false, true]) {
    for (const { name, args } of modes) {
      await t.test(`${name}, ${alternate ? 'alternate' : 'default'} index`, async t => {
        const repo = await fixture(t);
        repo.success(repo.install());
        repo.git('commit', '-qm', 'test: initialize fixture');
        if (alternate) {
          await cp(join(repo.root, '.git/index'), join(repo.root, '.git/alternate-index'));
          repo.env.GIT_INDEX_FILE = '.git/alternate-index';
        }
        await repo.put('unrelated.txt', 'Keep this staged change.\n');
        await repo.put(sourcePath, documented('Staged source change.'));
        repo.git('add', sourcePath, 'unrelated.txt');
        await repo.put('unrelated.txt', 'Keep this unstaged change too.\n');
        await repo.put(sourcePath, documented('Path-limited working source.'));
        const head = repo.git('rev-parse', 'HEAD');
        const before = await state(repo);
        const defaultIndex = await readFile(join(repo.root, '.git/index'));
        const failed = repo.run('git', ['commit', '-qm', 'test: reject partial commit', ...args]);
        assert.equal(failed.status, 1, `${failed.stdout}\n${failed.stderr}`);
        assert.match(failed.stderr, /Path-limited commits.*stage.*commit normally/);
        assert.deepEqual(await state(repo), before);
        assert.equal(repo.git('rev-parse', 'HEAD'), head);
        assert.deepEqual(await readFile(join(repo.root, '.git/index')), defaultIndex);
        assert.equal(repo.staged('unrelated.txt'), 'Keep this staged change.\n');
        assert.equal(await repo.read('unrelated.txt'), 'Keep this unstaged change too.\n');
        assert.equal(repo.staged(pagePath), repo.git('show', `HEAD:${pagePath}`));
        assert.equal(await repo.read(pagePath), repo.staged(pagePath));
        assert.deepEqual((await readdir(join(repo.root, '.git'))).filter(path => path.endsWith('.lock')), []);
        await repo.cleanScratch();
      });
    }
  }
});

test('ordinary alternate-index commits update only the supplied index', async t => {
  for (const absolute of [false, true]) {
    await t.test(absolute ? 'absolute path' : 'relative path', async t => {
      const repo = await fixture(t);
      repo.success(repo.install());
      repo.git('commit', '-qm', 'test: initialize fixture');
      const defaultIndex = await readFile(join(repo.root, '.git/index'));
      const alternate = join(repo.temporary, 'next-index-123.lock');
      await cp(join(repo.root, '.git/index'), alternate);
      repo.env.GIT_INDEX_FILE = absolute ? alternate : '../next-index-123.lock';
      await repo.put(sourcePath, documented('From the alternate index.'));
      repo.git('add', sourcePath);
      repo.git('commit', '-qm', 'test: use an alternate index');
      assert.match(repo.git('show', `HEAD:${pagePath}`), /From the alternate index\./);
      assert.equal(repo.staged(pagePath), repo.git('show', `HEAD:${pagePath}`));
      assert.equal(await repo.read(pagePath), repo.staged(pagePath));
      assert.equal(repo.git('status', '--porcelain'), '');
      assert.deepEqual(await readFile(join(repo.root, '.git/index')), defaultIndex);
      await repo.cleanScratch();
    });
  }
});

test('commit --include updates the retained index without dropping unrelated staged changes', async t => {
  const repo = await fixture(t);
  repo.success(repo.install());
  repo.git('commit', '-qm', 'test: initialize fixture');
  await repo.put(sourcePath, documented('Included by commit --include.'));
  await repo.put('unrelated.txt', 'Included staged content.\n');
  repo.git('add', 'unrelated.txt');
  repo.git('commit', '-qm', 'test: include a source path', '--include', '--', sourcePath);
  assert.match(repo.git('show', `HEAD:${pagePath}`), /Included by commit --include\./);
  assert.equal(repo.git('show', 'HEAD:unrelated.txt'), 'Included staged content.\n');
  assert.equal(repo.git('status', '--porcelain'), '');
  await repo.cleanScratch();
});

test('commit -a updates the alternate index and commits current documentation', async t => {
  const repo = await fixture(t);
  repo.success(repo.install());
  repo.git('commit', '-qm', 'Initial fixture');
  await repo.put(sourcePath, documented('Included by commit -a.'));
  repo.git('commit', '-qam', 'Changed fixture');
  assert.equal(repo.git('show', `HEAD:${sourcePath}`), documented('Included by commit -a.'));
  assert.match(repo.git('show', `HEAD:${pagePath}`), /Included by commit -a\./);
  assert.equal(repo.git('status', '--porcelain'), '');
  await repo.put(sourcePath, 'struct Undocumented {}\n');
  const before = await state(repo);
  const failed = repo.run('git', ['commit', '-qam', 'Invalid fixture']);
  assert.notEqual(failed.status, 0);
  assert.match(failed.stderr, /undocumented declarations/);
  assert.deepEqual(await state(repo), before);
  await repo.cleanScratch();
});

test('missing npm dependencies or cached parser fails with setup instructions and no source leaks', async t => {
  for (const dependency of ['package', 'grammar']) {
    await t.test(dependency, async t => {
      const repo = await fixture(t);
      await rm(join(repo.root, 'node_modules'));
      if (dependency === 'grammar') {
        await mkdir(join(repo.root, 'node_modules'));
        await symlink(join(project, 'node_modules/web-tree-sitter'), join(repo.root, 'node_modules/web-tree-sitter'), 'dir');
      }
      await repo.put('Chronos/Untracked.swift', 'struct PRIVATE_LOCAL_SOURCE {}\n');
      const before = await state(repo);
      const result = repo.hook();
      assert.equal(result.status, 1);
      assert.match(result.stderr, /Node >=22\.18\.0.*\.\/scripts\/docs-setup\.sh/);
      assert.deepEqual(await state(repo), before);
      assert.equal(repo.git('ls-files', '--', 'docs/api', 'Chronos/Untracked.swift'), '');
      await repo.cleanScratch();
    });
  }
});

test('staged source symlinks cannot read private worktree content outside the snapshot', async t => {
  const repo = await fixture(t);
  const outside = join(repo.temporary, 'private.swift');
  await writeFile(outside, documented('PRIVATE_SOURCE_NOT_IN_THE_INDEX'));
  await symlink(outside, join(repo.root, 'Chronos/Link.swift'));
  repo.git('add', 'Chronos/Link.swift');
  const before = await state(repo);
  const result = repo.hook();
  assert.equal(result.status, 1);
  assert.match(result.stderr, /Staged symlinks are not supported/);
  assert.doesNotMatch(result.stdout + result.stderr, /PRIVATE_SOURCE_NOT_IN_THE_INDEX/);
  assert.deepEqual(await state(repo), before);
  await repo.cleanScratch();
});

test('concurrent index edits are detected and preserved without publishing docs', async t => {
  const repo = await fixture(t);
  const ready = join(repo.temporary, 'ready');
  const release = join(repo.temporary, 'release');
  repo.env.HOOK_TEST_READY = ready;
  repo.env.HOOK_TEST_RELEASE = release;
  const cli = await repo.read('scripts/api-docs/cli.ts');
  await repo.put('scripts/api-docs/cli.ts', `
const testFS = await import('node:fs/promises');
await testFS.writeFile(process.env.HOOK_TEST_READY!, 'ready');
while (!(await testFS.access(process.env.HOOK_TEST_RELEASE!).then(() => true, () => false))) {
  await new Promise(resolve => setTimeout(resolve, 10));
}
${cli}`);
  repo.git('add', 'scripts/api-docs/cli.ts');
  const child = spawn('./.githooks/pre-commit', { cwd: repo.root, env: repo.env, stdio: ['ignore', 'pipe', 'pipe'] });
  let stderr = '';
  child.stderr.setEncoding('utf8').on('data', chunk => { stderr += chunk; });
  child.stdout.resume();
  const done = new Promise<number | null>((resolve, reject) => {
    child.once('error', reject);
    child.once('close', resolve);
  });
  try {
    const deadline = Date.now() + 15_000;
    while (!(await lstat(ready).then(() => true, () => false))) {
      assert.equal(child.exitCode, null, stderr);
      assert.ok(Date.now() < deadline, 'generator did not reach the test barrier');
      await delay(20);
    }
    await repo.put('concurrent.txt', 'Staged by another process.\n');
    repo.git('add', 'concurrent.txt');
    const concurrent = await state(repo);
    await writeFile(release, 'release');
    assert.equal(await done, 1, stderr);
    assert.match(stderr, /index changed during generation; retry the commit/);
    assert.deepEqual(await state(repo), concurrent);
    await assert.rejects(lstat(join(repo.root, '.git/index.lock')), { code: 'ENOENT' });
    await repo.cleanScratch();
  } finally {
    await writeFile(release, 'release');
    if (child.exitCode === null) child.kill();
    await done;
  }
});

test('an existing Git index lock is never overwritten or removed', async t => {
  const repo = await fixture(t);
  await repo.put('.git/index.lock', 'Another Git operation owns this lock.\n');
  const before = await state(repo);
  const result = repo.hook();
  assert.equal(result.status, 1);
  assert.match(result.stderr, /index is locked/);
  assert.deepEqual(await state(repo), before);
  assert.equal(await repo.read('.git/index.lock'), 'Another Git operation owns this lock.\n');
  await repo.cleanScratch();
});

test('installer refuses a custom hooksPath and existing executable local hooks without changing config', async t => {
  await t.test('custom hooksPath', async t => {
    const repo = await fixture(t);
    repo.git('config', 'core.hooksPath', 'custom-hooks');
    const before = await repo.read('.git/config');
    const result = repo.install();
    assert.equal(result.status, 1);
    assert.match(result.stderr, /Refusing to replace existing core.hooksPath=custom-hooks/);
    assert.equal(await repo.read('.git/config'), before);
  });
  await t.test('executable local hook', async t => {
    const repo = await fixture(t);
    await repo.put('.git/hooks/pre-push', '#!/bin/sh\nexit 0\n');
    await chmod(join(repo.root, '.git/hooks/pre-push'), 0o755);
    const before = await repo.read('.git/config');
    const result = repo.install();
    assert.equal(result.status, 1);
    assert.match(result.stderr, /Refusing to bypass existing executable hook: .*pre-push/);
    assert.equal(await repo.read('.git/config'), before);
    assert.equal(await repo.read('.git/hooks/pre-push'), '#!/bin/sh\nexit 0\n');
    await chmod(join(repo.root, '.git/hooks/pre-push'), 0o644);
    repo.success(repo.install());
  });
});
