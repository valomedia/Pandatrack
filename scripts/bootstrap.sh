#!/usr/bin/env bash

#
# bootstrap.sh
# Pandatrack
#
# Build host tools and resolve app packages before opening Xcode.
#

set -euo pipefail

SRCROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${SRCROOT}"

swift build --package-path Tools --configuration release --product swiftgen
xcodebuild -resolvePackageDependencies \
  -workspace Chronos.xcworkspace \
  -scheme Pandatrack

git config core.hooksPath .githooks
