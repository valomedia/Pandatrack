# Pandatrack

A time-tracker for iOS.

## Development

On macOS with Xcode selected, bootstrap Swift Package Manager dependencies
before opening the workspace:

```sh
./scripts/bootstrap.sh
open Chronos.xcworkspace
```

Run Xcode static analysis with the repository-local lint command:

```sh
./scripts/lint.sh
```

Use the `Pandatrack` scheme for builds and tests.
The app libraries are SwiftPM dependencies in `Chronos.xcodeproj`.
SwiftGen is a separate host tool in `Tools/Package.swift`;
bootstrap builds it before Xcode runs `Chronos/swiftgen.sh`.
The generation config, templates, and ignored `*+Generated.swift` outputs are unchanged.
Rerun bootstrap after changing dependencies or deleting `Tools/.build`.

## Dependency updates

Renovate tracks app package requirements through the Xcode custom manager,
SwiftGen through its native Swift manager,
and CI actions/runners through its GitHub Actions manager.
Keep package versions exact when editing the Xcode project.

Commit both `Tools/Package.resolved` and
`Chronos.xcworkspace/xcshareddata/swiftpm/Package.resolved`.
After a dependency update, run `./scripts/bootstrap.sh` on macOS
and commit any lockfile changes before merging.
The custom Xcode manager updates requirements, not the workspace lockfile.
Renovate does not support Swift lockfile maintenance;
use `swift package --package-path Tools update` to refresh transitive tool dependencies,
then rerun bootstrap and the Xcode checks.
