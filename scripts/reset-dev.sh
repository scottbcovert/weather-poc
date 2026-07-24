#!/usr/bin/env bash
# Tear down all worktree dev environments: removes each worktree, deletes its
# scratch org, and deletes the feature branches. Safe to run repeatedly.
set -uo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel)"
REPO_NAME="$(basename "$REPO_ROOT")"

git -C "$REPO_ROOT" worktree list --porcelain | awk '/^worktree /{print $2}' | while read -r wt; do
    [[ "$wt" == "$REPO_ROOT" ]] && continue
    case "$(basename "$wt")" in
        "$REPO_NAME"-*)
            slug="$(basename "$wt")"
            slug="${slug#"$REPO_NAME"-}"
            if sf org delete scratch --target-org "$slug-org" --no-prompt >/dev/null 2>&1; then
                echo "✔ Deleted scratch org $slug-org"
            fi
            git -C "$REPO_ROOT" worktree remove --force "$wt" && echo "✔ Removed worktree $wt"
            ;;
    esac
done
git -C "$REPO_ROOT" worktree prune

# Sweep any leftover sibling directories git no longer knows about
# (e.g. worktrees orphaned by a deleted/rebuilt .git), plus their orgs.
for d in "$(dirname "$REPO_ROOT")/$REPO_NAME"-*; do
    [[ -d "$d" ]] || continue
    slug="$(basename "$d")"
    slug="${slug#"$REPO_NAME"-}"
    if sf org delete scratch --target-org "$slug-org" --no-prompt >/dev/null 2>&1; then
        echo "✔ Deleted scratch org $slug-org"
    fi
    rm -rf "$d" && echo "✔ Removed directory $d"
done

for b in $(git -C "$REPO_ROOT" for-each-ref --format='%(refname:short)' refs/heads/feature); do
    git -C "$REPO_ROOT" branch -D "$b" >/dev/null && echo "✔ Deleted branch $b"
done

echo "✔ All worktree dev environments removed"
