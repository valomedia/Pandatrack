#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
node --input-type=module -e '
  const [major, minor] = process.versions.node.split(".").map(Number);
  if (major < 22 || (major === 22 && minor < 18)) {
    console.error("Swift documentation tooling requires Node >=22.18.0.");
    process.exit(1);
  }
'
# Include development dependencies even when NODE_ENV=production.
npm ci --ignore-scripts --include=dev
node scripts/api-docs/setup.ts
