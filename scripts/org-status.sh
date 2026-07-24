#!/usr/bin/env bash
# Show the scratch org status of every worktree dev environment.
#
# Usage: scripts/org-status.sh [--watch]
#   --watch   re-render every 5s until no org is still creating
set -uo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel)"
REPO_NAME="$(basename "$REPO_ROOT")"

CREATING=0
print_table() {
    CREATING=0
    local found=0 name slug status
    printf '%-42s %-32s %s\n' 'WORKTREE' 'ORG' 'STATUS'
    while read -r wt; do
        [[ "$wt" == "$REPO_ROOT" ]] && continue
        case "$(basename "$wt")" in
            "$REPO_NAME"-*)
                found=1
                name="$(basename "$wt")"
                slug="${name#"$REPO_NAME"-}"
                status="$(cat "$wt/.org-status" 2>/dev/null || echo '(no org)')"
                [[ "$status" == "creating" ]] && CREATING=1
                printf '%-42s %-32s %s\n' "$name" "$slug-org" "$status"
                ;;
        esac
    done < <(git -C "$REPO_ROOT" worktree list --porcelain | awk '/^worktree /{print $2}')
    [[ "$found" == 0 ]] && echo '(no worktrees)'
    return 0
}

if [[ "${1:-}" == "--watch" ]]; then
    while true; do
        clear
        print_table
        [[ "$CREATING" == 0 ]] && exit 0
        sleep 5
    done
else
    print_table
fi
