# Pandatrack

A time-tracker for iOS.

## Development

On macOS with Xcode selected, bootstrap Swift Package Manager dependencies
and install the repository's commit hook before opening the workspace:

```sh
./scripts/bootstrap.sh
open Chronos.xcworkspace
```

Run Xcode static analysis with the repository-local lint command:

```sh
./scripts/lint.sh
```

## API documentation

Use Xcode with Swift 6.3 or newer:
the bundled Swift-DocC must support `--enable-experimental-markdown-output`.
Python 3.9 or newer is also required for filtering symbol graphs and exporting pages.
After bootstrap, generate the Markdown reference with:

```sh
./scripts/docs.sh
```

The output is `docs/api/README.md` and its linked Markdown pages.
Edit Swift doc comments, not generated pages.
The generator builds the Debug iOS Simulator app without signing,
extracts compiler symbol graphs, checks documentation coverage,
and runs Swift-DocC's experimental Markdown renderer.
No running simulator is needed.

The pre-commit hook runs the same generator on the staged source snapshot
and stages only `docs/api` alongside your changes.
Missing doc comments stop the commit and report the declaration's file and line.
The hook is installed by bootstrap;
to install it separately, run `git config core.hooksPath .githooks`.

Coverage includes internal, public, and open handwritten app declarations,
including custom members in extensions of SDK types.
Private/fileprivate declarations, generated files, tests, preview providers
and preview/sample helpers, synthesized members, and inherited implementations
(such as SwiftUI `body`) are excluded.
Extension blocks are grouping containers; their custom members need comments.
Handwritten `*+CoreDataClass.swift` files remain in scope.
Coverage follows the compiler's active Debug iOS Simulator configuration,
not declarations in inactive conditional-compilation branches.
