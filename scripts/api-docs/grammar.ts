import { createHash } from 'node:crypto';
import { readFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { Language, Parser } from 'web-tree-sitter';

/** Pinned upstream WASM grammar; updates must also replace its verified digest. */
export const grammarUrl = 'https://github.com/alex-pinkus/tree-sitter-swift/releases/download/0.7.3/tree-sitter-swift.wasm';
/** Expected SHA-256 of the release artifact, checked before loading executable bytes. */
export const grammarSha256 = '0258a7ef17303a8079ffe0748b3583d59656b5c3e8653fca7b6451b3e6689eb2';
/** Ignored local cache shared with the hook's staged snapshot through node_modules. */
export const grammarPath = fileURLToPath(new URL('../../node_modules/.cache/swift-docs/tree-sitter-swift.wasm', import.meta.url));

/** Reject unverified grammar bytes both at installation and at runtime. */
export function verifyGrammar(bytes: Uint8Array): void {
  if (createHash('sha256').update(bytes).digest('hex') !== grammarSha256) {
    throw new Error('Swift grammar checksum mismatch; run ./scripts/docs-setup.sh.');
  }
}

/** Load only the local cache; generation and validation never use the network. */
export async function createParser(path = grammarPath): Promise<Parser> {
  let bytes: Buffer;
  try {
    bytes = await readFile(path);
  } catch (error) {
    throw new Error(`Cannot read Swift grammar at ${path}; run ./scripts/docs-setup.sh.`, { cause: error });
  }
  verifyGrammar(bytes);
  await Parser.init();
  const language = await Language.load(bytes);
  const parser = new Parser();
  parser.setLanguage(language);
  return parser;
}
