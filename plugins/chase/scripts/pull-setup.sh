#!/bin/sh
# SessionStart hook: update this device's clone of dev-setup in the background, so the next session has the
# newest global rules. install.sh records where the clone is; with no clone (a cloud session), this does nothing.
# Only a clean checkout of main is pulled, and only fast-forward, so it never touches work in progress.
# What this prints goes to Claude. It's silent unless the rules on this device may be old.
dir=$(git config --global dev-setup.dir 2>/dev/null) || exit 0
[ -d "$dir/.git" ] || exit 0
failed="$dir/.git/dev-setup-pull-failed" # the last pull's error, there only while pulls are failing
old() { echo "The global rules on this device may be old: its dev-setup clone $1. Say so once. ./install.sh --check there has more."; }
branch=$(git -C "$dir" branch --show-current)
if [ "$branch" != main ]; then old "is on ${branch:-no branch}, not main"; exit 0; fi
if [ -n "$(git -C "$dir" status --porcelain)" ]; then old "has uncommitted changes"; exit 0; fi
if [ -s "$failed" ]; then old "failed its last pull ($(cat "$failed"))"; fi
(
  if err=$(GIT_TERMINAL_PROMPT=0 git -C "$dir" pull --ff-only --quiet 2>&1); then rm -f "$failed"
  else printf '%s\n' "${err:-no reason given}" | tail -n 1 > "$failed"; fi
) < /dev/null > /dev/null 2>&1 &
exit 0
