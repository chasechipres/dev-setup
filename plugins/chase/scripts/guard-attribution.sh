#!/bin/sh
# PreToolUse hook: stop a commit or PR command whose text carries AI attribution, in any repo, on any device.
# It reads only the command itself. Text passed in a file (git commit -F) is caught by the repo's own commit-msg
# hook and CI check, which use the same no-attribution script.
input=$(cat)
case "$input" in
  *"git commit"* | *"git -C "*" commit"* | *"gh pr create"* | *"gh pr edit"* | *"gh pr merge"* | *"gh api"*"/pulls"*) ;;
  *) exit 0 ;;
esac
check="$(dirname "$0")/../skills/new-repo/templates/githooks/no-attribution"
# The hook's input is one line of JSON: put each line of the message, and each field, on a line of its own.
if ! printf '%s\n' "$input" | awk '{ gsub(/\\n|","/, "\n") } 1' | sh "$check" - --pr > /dev/null; then
  echo "Blocked: this commit or PR text has AI attribution. Remove the Co-Authored-By line, session link or footer and run it again." >&2
  exit 2
fi
exit 0
