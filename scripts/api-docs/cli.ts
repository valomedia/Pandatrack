import { execFileSync } from 'node:child_process';
import { readFile } from 'node:fs/promises';
import { join, resolve } from 'node:path';
import { createParser } from './grammar.ts';
import { extract, sourceExclusion } from './extract.ts';
import { applyPolicy, coverageDiagnostics, meaningfulDocumentation, missingDocumentation } from './policy.ts';
import { render, syncPages, validateOutput } from './render.ts';

async function main(): Promise<void> {
  let check = false;
  let inventoryOnly = false;
  let outputArgument: string | undefined;
  const args = process.argv.slice(2);
  for (let index = 0; index < args.length; index++) {
    const arg = args[index];
    if (arg === '--check') check = true;
    else if (arg === '--inventory') inventoryOnly = true;
    else if (arg === '--out' && args[index + 1] && !args[index + 1].startsWith('--')) outputArgument = args[++index];
    else if (arg === '--help') {
      console.log('Usage: npm run docs -- [--check | --inventory] [--out path]\n\n--inventory prints all declaration decisions and missing coverage as JSON.\n--check validates coverage and exact generated-page freshness without writes.\n--out stages pages elsewhere; source links still target the canonical docs/api location.');
      return;
    } else throw new Error(`Unknown or incomplete option: ${arg}`);
  }
  if (check && inventoryOnly) throw new Error('--check and --inventory are mutually exclusive.');
  const root = execFileSync('git', ['rev-parse', '--show-toplevel'], { encoding: 'utf8' }).trim();
  const output = outputArgument ? resolve(outputArgument) : join(root, 'docs', 'api');
  if (!inventoryOnly) await validateOutput(root, output);
  // Git wildcards cross directory separators here, including top-level Chronos/*.swift.
  const paths = execFileSync('git', ['ls-files', '-z', '--', 'Chronos/*.swift'], { cwd: root, encoding: 'utf8' }).split('\0').filter(path => path && !sourceExclusion(path)).sort();
  if (!paths.length) throw new Error('No tracked Chronos Swift sources found; refusing an empty documentation inventory.');
  const sources = await Promise.all(paths.map(async path => ({ path, text: await readFile(join(root, path), 'utf8') })));
  const parser = await createParser();
  let inventory;
  try {
    inventory = applyPolicy(extract(parser, sources));
  } finally {
    parser.delete();
  }
  if (inventoryOnly) {
    console.log(JSON.stringify({
      sources: paths,
      missing: missingDocumentation(inventory),
      declarations: inventory.declarations.map(declaration => ({ ...declaration, required: !declaration.exclusion, documented: meaningfulDocumentation(declaration.doc) })),
    }, null, 2));
    return;
  }
  const diagnostics = coverageDiagnostics(inventory);
  // Do not render, remove, or update anything until all source coverage is valid.
  if (diagnostics.length) throw new Error(`${diagnostics.join('\n')}\n${diagnostics.length} undocumented declarations across ${sources.length} parsed Swift sources.\nInspect the full inventory with: npm run docs -- --inventory`);
  const changes = await syncPages(render(inventory), output, check);
  if (check && changes.length) throw new Error(`${changes.join('\n')}\nAPI documentation is not current; run npm run docs.`);
  console.log(`${check ? 'Checked' : 'Generated'} API documentation for ${sources.length} Swift sources (${inventory.declarations.filter(declaration => !declaration.exclusion).length} declarations).`);
}

main().catch(error => {
  console.error(error instanceof Error ? error.message : error);
  process.exitCode = 1;
});
