#!/usr/bin/env sh
# Brings upstream OpenVitals (Hale-MTU/OpenVitals) into this fork: fast-forwards the local
# main to upstream's, then merges it into a feature branch. Nothing is pushed.
#
#   scripts/sync-upstream.sh [branch]     (default: the current branch)
#
# The body measurement work keeps to files of its own (features/circumference,
# features/progressphotos, features/bodyfolder, tools/body-dashboard), so a merge
# conflicts only where it registers itself: the Room version and migrations, the Hilt
# modules, the navigation and Add entry wiring, the strings and the docs.
set -eu

UPSTREAM_URL="https://github.com/Hale-MTU/OpenVitals.git"
branch="${1:-$(git rev-parse --abbrev-ref HEAD)}"

if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
    echo "The working tree has changes; commit or stash them first." >&2
    exit 1
fi

git remote get-url upstream >/dev/null 2>&1 || git remote add upstream "$UPSTREAM_URL"
git fetch upstream main

git switch main
git merge --ff-only upstream/main
git submodule update --init --recursive

if [ "$branch" != "main" ]; then
    git switch "$branch"
    if ! git merge --no-edit main; then
        echo "Merge conflicts: resolve them, then 'git commit'." >&2
        echo "If upstream raised the Room version, renumber this branch's migration after theirs." >&2
        exit 1
    fi
    git submodule update --init --recursive
fi

echo "Synced $branch with upstream/main. Next: run the checks, then push main and $branch."
