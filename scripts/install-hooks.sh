#!/bin/sh
set -eu

cd "$(dirname "$0")/.."
root=$(git rev-parse --show-toplevel)
cd "$root"

# Respect local, global, and worktree-specific hook configuration.
if current=$(git config --get core.hooksPath); then
    if [ "$current" != '.githooks' ]; then
        printf 'Refusing to replace existing core.hooksPath=%s. Integrate the API docs hook manually or explicitly remove that setting first.\n' "$current" >&2
        exit 1
    fi
fi

# Do not silently disable a developer's existing executable hooks.
# Git's shipped *.sample files are inactive and do not count.
git_common_dir=$(git rev-parse --path-format=absolute --git-common-dir)
for hook in "$git_common_dir/hooks/"*; do
    case "$hook" in *.sample) continue ;; esac
    if [ -f "$hook" ] && [ -x "$hook" ]; then
        printf 'Refusing to bypass existing executable hook: %s. Integrate it manually before installing .githooks.\n' "$hook" >&2
        exit 1
    fi
done

if [ ! -x .githooks/pre-commit ]; then
    printf 'Missing executable .githooks/pre-commit; restore it or run chmod +x .githooks/pre-commit.\n' >&2
    exit 1
fi
git config --local core.hooksPath .githooks
printf 'Installed repository hooks (core.hooksPath=.githooks).\n'
