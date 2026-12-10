#!/usr/bin/env bash

#
# swiftgen.sh
# Chronos
#

#
# Code Generation
#
# This script generates code from the Core Data model, XCode assets and
# resources.
#

set -euo pipefail

if [[ -z "${SRCROOT:-}" ]]; then
  SRCROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fi

SWIFTGEN="${SRCROOT}/Tools/.build/release/swiftgen"

if [[ ! -x "${SWIFTGEN}" ]]; then
  echo "error: SwiftGen is not built. Run './scripts/bootstrap.sh' before building in Xcode." >&2
  exit 1
fi

cd "${SRCROOT}/Chronos"

exec "${SWIFTGEN}"
