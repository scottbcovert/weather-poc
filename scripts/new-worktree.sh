#!/usr/bin/env bash
# Create a git worktree with its own scratch org for isolated manual testing.
#
# Usage: scripts/new-worktree.sh <branch> [--no-org]
#   scripts/new-worktree.sh feature/forecast
#   scripts/new-worktree.sh feature/forecast --no-org   # worktree only, skip the org
set -euo pipefail

BRANCH="${1:?Usage: scripts/new-worktree.sh <branch> [--no-org]}"
NO_ORG="${2:-}"

REPO_ROOT="$(git rev-parse --show-toplevel)"
REPO_NAME="$(basename "$REPO_ROOT")"
SLUG="${BRANCH//\//-}"
WORKTREE_DIR="$(dirname "$REPO_ROOT")/$REPO_NAME-$SLUG"
ORG_ALIAS="$SLUG-org"

if git -C "$REPO_ROOT" show-ref --verify --quiet "refs/heads/$BRANCH"; then
    git -C "$REPO_ROOT" worktree add "$WORKTREE_DIR" "$BRANCH"
else
    git -C "$REPO_ROOT" worktree add -b "$BRANCH" "$WORKTREE_DIR" main
fi
echo "✔ Worktree ready: $WORKTREE_DIR"

if [[ "$NO_ORG" == "--no-org" ]]; then
    exit 0
fi

# Worktrees don't inherit the main checkout's local .sf config, so the DevHub must
# be explicit: set DEVHUB_ALIAS in your shell or a global default
# (`sf config set target-dev-hub <alias> --global`).
DEVHUB_FLAG=()
if [[ -n "${DEVHUB_ALIAS:-}" ]]; then
    DEVHUB_FLAG=(--target-dev-hub "$DEVHUB_ALIAS")
elif ! sf config get target-dev-hub --json 2>/dev/null | grep -q '"value"'; then
    echo "✖ No DevHub configured. Export DEVHUB_ALIAS=<alias> or run: sf config set target-dev-hub <alias> --global"
    exit 1
fi

# Create the org in the background so you can keep working; --set-default only
# touches THIS worktree's local .sf/config.json — each worktree remembers its own org.
# Progress is tracked in $WORKTREE_DIR/.org-status (creating/ready/failed) — check it
# any time with `npm run dev:status`.
echo "creating" >"$WORKTREE_DIR/.org-status"
(
    cd "$WORKTREE_DIR"
    # ${arr[@]+...} keeps `set -u` happy when the array is empty on bash 3.2 (macOS default)
    if sf org create scratch --definition-file config/project-scratch-def.json ${DEVHUB_FLAG[@]+"${DEVHUB_FLAG[@]}"} \
        --alias "$ORG_ALIAS" --duration-days 1 --set-default --wait 15 >.org-setup.log 2>&1 &&
        sf project deploy start >>.org-setup.log 2>&1 &&
        sf org assign permset --name Weather_User >>.org-setup.log 2>&1; then
        echo "ready" >.org-status
        echo "✔ Scratch org '$ORG_ALIAS' ready and source deployed (default for $REPO_NAME-$SLUG)"
    else
        echo "failed" >.org-status
        echo "✖ Scratch org setup failed for '$ORG_ALIAS' — see $WORKTREE_DIR/.org-setup.log"
    fi
) &
echo "⏳ Creating scratch org '$ORG_ALIAS' in the background... (npm run dev:status to check)"
