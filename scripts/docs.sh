#!/usr/bin/env bash
# Copyright (c) 2026.
# valo.media GmbH
# All rights reserved.

# Build the app's symbol graphs and generate its Markdown API reference.
set -euo pipefail

SRCROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${SRCROOT}"

work="$(mktemp -d "${TMPDIR:-/tmp}/pandatrack-docs.XXXXXX")"
trap 'rm -rf -- "$work"' EXIT
trap 'exit 1' HUP INT TERM
mkdir "${work}/symbols"

# The compiler handles access control and inherited protocol implementations.
# Only the app's graphs are passed to DocC, including extensions of SDK types.
xcodebuild build \
  -workspace Chronos.xcworkspace \
  -scheme Pandatrack \
  -configuration Debug \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath "${work}/build" \
  CODE_SIGNING_ALLOWED=NO \
  ONLY_ACTIVE_ARCH=YES \
  "OTHER_SWIFT_FLAGS=\$(inherited) -emit-symbol-graph -emit-symbol-graph-dir ${work}/symbols -symbol-graph-minimum-access-level internal -symbol-graph-skip-synthesized-members -Xfrontend -skip-protocol-implementations -Xfrontend -emit-extension-block-symbols"

python3 scripts/filter-symbol-graphs.py "${work}/symbols" "${work}/filtered"
xcrun docc convert \
  --additional-symbol-graph-dir "${work}/filtered" \
  --fallback-display-name Chronos \
  --fallback-bundle-identifier media.valo.Pandatrack \
  --enable-experimental-markdown-output \
  --no-transform-for-static-hosting \
  --output-dir "${work}/api.doccarchive"

python3 scripts/export-api-markdown.py "${work}/api.doccarchive" docs/api
