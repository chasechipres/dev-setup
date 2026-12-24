#!/bin/sh
# SessionStart hook: update this device's clone of claude-setup in the background, so the next session has the
# newest global rules. install.sh records where the clone is; with no clone (a cloud session), this does nothing.
# Only a clean checkout of main is pulled, and only fast-forward, so it never touches work in progress.
dir=$(git config --global claude-setup.dir 2>/dev/null) || exit 0
[ -d "$dir/.git" ] || exit 0
[ "$(git -C "$dir" branch --show-current)" = main ] || exit 0
[ -z "$(git -C "$dir" status --porcelain)" ] || exit 0
(GIT_TERMINAL_PROMPT=0 git -C "$dir" pull --ff-only --quiet </dev/null >/dev/null 2>&1 &)
exit 0
