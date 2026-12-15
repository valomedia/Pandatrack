#!/usr/bin/env bash

#
# bootstrap.sh
# Pandatrack
#
# Set up documentation hooks, build host tools, and resolve app packages.
#

set -euo pipefail

SRCROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${SRCROOT}"

./scripts/docs-setup.sh
./scripts/install-hooks.sh

swift build --package-path Tools --configuration release --product swiftgen
xcodebuild -resolvePackageDependencies \
  -workspace Chronos.xcworkspace \
  -scheme Pandatrack
