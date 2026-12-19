# AGENTS.md – Pandatrack

## Project
- Pandatrack is an iOS time-tracking app.
- The Xcode workspace is `Chronos.xcworkspace`; the app target is `Chronos (iOS)`.
- Source is Swift/SwiftUI with Core Data and a SwiftGen build phase.

## Commands
- `./scripts/bootstrap.sh` - build SwiftGen with SwiftPM, resolve app packages, and install `.githooks` on macOS with Xcode selected.
  Rerun after dependency changes or deleting `Tools/.build`.
- `open Chronos.xcworkspace` - open the app in Xcode for local development.
- `xcodebuild -workspace Chronos.xcworkspace -scheme Pandatrack -destination 'platform=iOS Simulator,name=<installed simulator>' build` - build the app on macOS with Xcode.
- `xcodebuild -workspace Chronos.xcworkspace -scheme Pandatrack -destination 'platform=iOS Simulator,name=<installed simulator>' test` - run unit and UI tests on macOS with Xcode.
- `./scripts/lint.sh` - run Xcode static analysis after bootstrap.
- `SRCROOT="$PWD" Chronos/swiftgen.sh` - regenerate SwiftGen outputs after bootstrap.
- `./scripts/docs.sh` - build Debug iOS Simulator symbol graphs, enforce doc comments, and generate `docs/api` Markdown using Swift-DocC.
  Requires Xcode with Swift 6.3+ and Python 3.9+; no running simulator is needed.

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
- The pre-commit hook regenerates and stages `docs/api` from the staged source snapshot.
  Edit Swift doc comments, not generated Markdown.
- Document internal/public/open handwritten declarations, including custom extension members.
  Generated files, tests, previews/sample support, private scopes, and inherited implementations are excluded.
  Handwritten `*+CoreDataClass.swift` files are included.
- Coverage follows the active Debug iOS Simulator configuration.
  Extension containers themselves do not need comments.
- Keep the hook aligned with connect-four's snapshot-generation pattern;
  do not add documentation-generation tests or extra hook safety machinery.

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
- Prefer an Xcode build or test run on macOS before reporting app changes.
- If working in a non-macOS environment,
  document that Xcode verification was unavailable and at least inspect the relevant Swift/Xcode project diff.
