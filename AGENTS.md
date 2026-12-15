# AGENTS.md – Pandatrack

## Project
- Pandatrack is an iOS time-tracking app.
- The Xcode workspace is `Chronos.xcworkspace`; the app target is `Chronos (iOS)`.
- Source is Swift/SwiftUI with Core Data and a SwiftGen build phase.

## Commands
- `./scripts/bootstrap.sh` - install documentation tooling/hooks, build SwiftGen with SwiftPM,
  and resolve app packages on macOS with Xcode selected; requires Node >=22.18 with npm.
  Rerun after dependency changes or deleting `Tools/.build` or `node_modules`.
- `./scripts/docs-setup.sh && ./scripts/install-hooks.sh` - documentation-only setup on Linux/macOS.
- `npm run docs` - validate Swift doc coverage and regenerate `docs/api`.
- `npm run docs:check` - validate coverage and generated-page freshness without writes.
- `npm test && npm run typecheck` - test and typecheck documentation tooling without Xcode.
- `open Chronos.xcworkspace` - open the app in Xcode for local development.
- `xcodebuild -workspace Chronos.xcworkspace -scheme Pandatrack -destination 'platform=iOS Simulator,name=<installed simulator>' build` - build the app on macOS with Xcode.
- `xcodebuild -workspace Chronos.xcworkspace -scheme Pandatrack -destination 'platform=iOS Simulator,name=<installed simulator>' test` - run unit and UI tests on macOS with Xcode.
- `./scripts/lint.sh` - run Xcode static analysis after bootstrap.
- `SRCROOT="$PWD" Chronos/swiftgen.sh` - regenerate SwiftGen outputs after bootstrap.

## Structure
- `Chronos/ChronosApp.swift` - SwiftUI app entry point.
- `Chronos/Controllers/` - app services such as persistence, timers, previews, and popup controllers.
- `Chronos/Models/` - Core Data model classes, domain types, builders, themes, and generated SwiftGen outputs.
- `Chronos/Views/` - SwiftUI screens, tabs, charts, controls, and view modifiers.
- `Chronos/Chronos.xcdatamodeld/` - Core Data schema.
- `Chronos/Assets.xcassets/` - colors, app icons, theme colors, and images.
- `Chronos/Resources/*.lproj/Localizable.strings` - localized strings.
- `Chronos/Settings.bundle/` - iOS Settings bundle.
- `Chronos/Templates/` and `Chronos/swiftgen.yml` - SwiftGen Stencil templates and generation config.
- `ChronosTests/` and `ChronosUITests/` - XCTest targets.

## Dependencies and generation
- `Chronos.xcodeproj/project.pbxproj` declares exact SwiftPM requirements for
  `fourplusone/observed-optional-object` and `apple/swift-collections`.
  Their `ObservedOptionalObject` and `OrderedCollections` products are linked to the app.
- `Tools/Package.swift` declares SwiftGen as a separate macOS executable dependency.
  Bootstrap builds it at `Tools/.build/release/swiftgen` with its resource bundles intact.
- The app target's `Run swiftgen` phase executes `Chronos/swiftgen.sh` before Sources.
  It invokes the already-built host tool, not SwiftPM inside the iOS build environment.
- Commit `Tools/Package.resolved` and `Chronos.xcworkspace/xcshareddata/swiftpm/Package.resolved`.
  Open the workspace consistently so Xcode uses the workspace lockfile.
- Renovate's native Swift manager reads the tools manifest;
  the custom manager in `renovate.json` reads exact Xcode package requirements.
  Rerun bootstrap and commit lockfile changes after updates.
  Swift transitive lockfile maintenance is manual; see `README.md`.
- SwiftGen outputs are `Chronos/Models/Assets+Generated.swift`,
  `Chronos/Models/CoreData+Generated.swift`,
  `Chronos/Models/Settings+Generated.swift`, and
  `Chronos/Models/Strings+Generated.swift`.
- `*+Generated.swift` files are ignored by git;
  update SwiftGen inputs, templates, or config instead of hand-editing generated output.

## API documentation
- Edit Swift doc comments, not generated `docs/api/*.md` pages; start at `docs/api/index.md`.
- Document internal/public/open handwritten declarations, including `private(set)` getters
  and handwritten `*+CoreDataClass.swift` APIs.
  Private/fileprivate scopes, generated sources, tests, previews, overrides,
  and recognized protocol witnesses are excluded; protocol requirements still need comments.
- `scripts/api-docs/` uses a pinned Tree-sitter Swift WASM parser without compiling the app.
  Witness matching is syntax-based; coverage policy and limitations are in `README.md`.
  Use `npm run --silent docs -- --inventory` to inspect inclusion/exclusion decisions.
- Standalone commands read tracked working-tree sources; stage new files before generating.
  The pre-commit hook generates from an isolated staged snapshot and stages only `docs/api`.
  It preserves unstaged source/docs and blocks missing comments without network access.
  Generated pages are staged despite ignore rules.
  Path-limited commits (`git commit -- <paths>` or `--only`) are rejected;
  stage the intended changes and commit without paths or `--only`.
- Hook setup is per clone and refuses to replace active custom hooks.
  Commit `package-lock.json`; rerun setup after dependency changes.
  Grammar updates require changing both the version URL and SHA-256 in `grammar.ts`.

## Working rules
- Follow the existing Swift style:
  file header comments, `// MARK:` sections, and small focused extensions or views.
- Keep changes to `Chronos.xcodeproj/project.pbxproj` and `Chronos/Chronos.xcdatamodeld/` minimal,
  because Xcode-owned files are noisy and easy to corrupt.
- When adding assets, localized strings, settings, or Core Data fields,
  update the matching SwiftGen file lists/config and regenerate outputs locally before relying on generated APIs.
- Debug simulator builds use preview/sample paths in `ChronosApp` and `PersistenceController.preview`;
  do not assume those code paths run in release or on device.

## Verification
- For doc/tooling changes run `npm test`, `npm run typecheck`, and `npm run docs:check`.
  These work on Linux and macOS without Xcode; CI runs them on both platforms.
- Prefer an Xcode build or test run on macOS before reporting app changes.
- If working in a non-macOS environment,
  document that Xcode verification was unavailable and at least inspect the relevant Swift/Xcode project diff.
