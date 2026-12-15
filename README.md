# Pandatrack

A time-tracker for iOS.

## Development

Install Node.js 22.18 or newer (including npm).
On macOS with Xcode selected, bootstrap the documentation tools and Git hook,
build SwiftGen, and resolve Swift Package Manager dependencies
before opening the workspace:

```sh
./scripts/bootstrap.sh
open Chronos.xcworkspace
```

Run Xcode static analysis with the repository-local lint command:

```sh
./scripts/lint.sh
```

## Swift API documentation

Browse the [generated API reference](docs/api/index.md).
Edit Swift doc comments, not the generated Markdown.
No Swift compiler, Xcode, simulator, or app build is needed to generate documentation.

For documentation-only development on Linux or macOS:

```sh
./scripts/docs-setup.sh
./scripts/install-hooks.sh
```

Setup installs the locked npm dependencies and downloads a checksum-pinned
[Tree-sitter Swift grammar](https://github.com/alex-pinkus/tree-sitter-swift).
Rerun it after dependency changes or deleting `node_modules`.
Hook installation is local to each clone;
it refuses to replace a custom `core.hooksPath` or bypass active hooks in `.git/hooks`.
If you already use hooks, integrate `.githooks/pre-commit` into your existing pre-commit hook.

```sh
npm run docs          # Validate comments and regenerate docs/api
npm run docs:check    # Check coverage and freshness without changing files
npm test              # Parser, renderer, CLI, and real Git-hook regression tests
npm run typecheck     # Check the TypeScript documentation tooling
```

### Commit behavior

The pre-commit hook validates **staged** Swift sources and generates and stages
only `docs/api`, using the staged generator and configuration.
Unstaged source edits, untracked files, and intent-to-add files cannot leak into the docs.
Missing or placeholder-only comments block the commit with file/line diagnostics.
A failed validation leaves the index and working files unchanged.
The hook works offline after setup; it never installs dependencies during a commit.
Path-limited commits (`git commit -- <paths>` or `--only`, including `--amend --only`)
are rejected before mutation because Git keeps a separate post-commit index
that would otherwise retain stale documentation.
Stage the intended changes with `git add`, then commit without paths or `--only`.
Normal commits, `git commit -a`, and `git commit --include` are supported.

Clean working-copy docs are refreshed after generation.
The hook clears `assume-unchanged` and `skip-worktree` flags on generated pages
so they cannot suppress documentation updates.
Generated pages are force-added even if ignore rules match them;
obsolete pages are removed from the index.
If there are unstaged or untracked documentation edits, they are preserved instead;
the staged docs still reflect the staged sources.
The hook rechecks edits made during publication and skips the working-copy refresh.
If a save reaches a moved backup too late to restore it safely,
the hook retains it under `docs/.api-docs.*` and prints its recovery path;
inspect the saved files before removing that directory.
Stage newly added Swift files before running the standalone commands,
which read Git-tracked paths from the working tree.
Staged symlinks are rejected by the hook to keep the snapshot self-contained.
CI independently checks documentation coverage, freshness, and the tooling tests.

### Coverage policy

Document handwritten non-private declarations under `Chronos/` with `///` or `/** ... */`.
Start with a meaningful one-sentence summary, then describe contracts and gotchas as needed.
Implicitly internal declarations are included, as are `private(set)` getters,
explicit initializers, enum cases, associated types, and custom operators.
Handwritten `*+CoreDataClass.swift` files are included.
Extension blocks group members and do not themselves need a comment.

Excluded from coverage and the reference:

- `private` and `fileprivate` declarations and their descendants, and function-local declarations.
- SwiftGen `*+Generated.swift` files, test targets, and `PreviewProvider+*.swift` helpers.
- `PreviewProvider` types/extensions and `#Preview` blocks, not whole production view files.
- Overrides and recognized inherited/protocol-witness members, such as SwiftUI `body`.
  Protocol requirements themselves still need documentation.

`SampleData` and preview factory properties on production types remain documented:
they also support debug simulator app execution.
Both conditional-compilation branches are inspected.
The checker is syntax-based, not a Swift type checker:
local protocol inheritance and a small framework witness table match member kind,
name, argument labels, and staticness, but not argument types or generic constraints.
Same-named definitions retain separate visibility and conformance contexts;
ambiguous inheritance or extension targets do not grant documentation exemptions.
Unknown framework witnesses may need comments or a targeted table addition;
unsupported syntax fails explicitly rather than silently dropping APIs.

The reference contains declared signatures and source links;
it omits implementations, initializer/default expressions, and compiler-inferred types.
Inspect coverage decisions with:

```sh
npm run --silent docs -- --inventory
```

The extractor, coverage rules, and renderer live in `scripts/api-docs/`.
Keep grammar version and SHA-256 together in `grammar.ts` when updating the parser,
then rerun setup, tests, typecheck, and generation.
Commit `package-lock.json` and generated docs along with source/tooling changes.
