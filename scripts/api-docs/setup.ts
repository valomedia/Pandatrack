import { mkdir, rename, rm, writeFile } from 'node:fs/promises';
import { dirname } from 'node:path';
import { grammarPath, grammarUrl, verifyGrammar } from './grammar.ts';

const temporary = `${grammarPath}.${process.pid}.tmp`;
try {
  const response = await fetch(grammarUrl, { signal: AbortSignal.timeout(120_000) });
  if (!response.ok) throw new Error(`Swift grammar download failed: HTTP ${response.status}`);
  const bytes = new Uint8Array(await response.arrayBuffer());
  verifyGrammar(bytes);
  await mkdir(dirname(grammarPath), { recursive: true });
  await writeFile(temporary, bytes, { flag: 'wx' });
  await rename(temporary, grammarPath);
  console.log(`Installed checksum-verified Swift grammar 0.7.3: ${grammarPath}`);
} catch (error) {
  console.error(error instanceof Error ? error.message : error);
  process.exitCode = 1;
} finally {
  await rm(temporary, { force: true });
}
