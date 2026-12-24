#!/usr/bin/env bash
# Test the installer and the two hooks in a throwaway home folder. CI runs this on Linux and Windows.
set -euo pipefail
src=$(cd "$(dirname "$0")/.." && pwd)
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
export HOME="$t/home" GIT_CONFIG_GLOBAL="$t/home/.gitconfig"; unset CLAUDE_CONFIG_DIR
repo="$HOME/Personal Projects/claude-setup" # a space in the path, like on my PC
mkdir -p "$HOME/.claude" "$repo"; cp -R "$src/." "$repo/"
ok() { echo "ok: $1"; }
fail() { echo "FAILED: $1" >&2; exit 1; }

echo "my old rules" > "$HOME/.claude/CLAUDE.md"
printf '{"theme": "dark", "model": "x"}' > "$HOME/.claude/settings.json"

rc=0; "$repo/install.sh" --check > /dev/null || rc=$?
[ $rc = 1 ] || fail "--check should report a device that isn't set up (exit $rc)"
[ "$(cat "$HOME/.claude/CLAUDE.md")" = "my old rules" ] || fail "--check changed a file"
ok "--check reports and changes nothing"

"$repo/install.sh" > /dev/null
[ "$(cat "$HOME/.claude/CLAUDE.md")" = '@~/Personal\ Projects/claude-setup/home/CLAUDE.md' ] || fail "import line: $(cat "$HOME/.claude/CLAUDE.md")"
grep -rqs "my old rules" "$HOME/.claude/backups" || fail "the old CLAUDE.md wasn't backed up"
grep -q '"theme": "dark"' "$HOME/.claude/settings.json" && grep -q '"sessionUrl": false' "$HOME/.claude/settings.json" || fail "settings merge"
ok "install keeps this device's settings and backs up what it replaces"

after=$("$repo/install.sh" --check) || fail "--check should pass after an install: $after"
before=$(ls "$HOME/.claude/backups" | wc -l); "$repo/install.sh" > /dev/null
[ "$(ls "$HOME/.claude/backups" | wc -l)" = "$before" ] || fail "a second install should change nothing"
ok "a second install changes nothing"

guard="$repo/plugins/chase/scripts/guard-attribution.sh"
try() { printf '%s' "$1" | sh "$guard" 2> /dev/null; }
try '{"tool_input":{"command":"git commit -m \"Fix\n\nCo-Authored-By: Claude <noreply@anthropic.com>\""}}' && fail "guard let a co-author line through"
try '{"tool_input":{"command":"gh pr create --body \"x https://claude.ai/code/session_1\""}}' && fail "guard let a session link through"
try '{"tool_input":{"command":"git commit -m \"x\n\nCo-Authored-By: Bo <bo@example.com>\"","description":"Ask Claude AI"}}' || fail "guard blocked a human co-author"
try '{"tool_input":{"command":"git commit -m \"Add claude-setup installer\""}}' || fail "guard blocked an ordinary commit"
try '{"tool_input":{"command":"grep -rn Co-Authored-By: Claude ."}}' || fail "guard blocked a command that isn't a commit"
ok "the attribution guard blocks only commits and PRs that carry it"

# session-start pull: one new commit upstream arrives; a dirty clone is left alone
git config --global user.name t; git config --global user.email t@example.com
git config --global core.autocrlf false; rm -rf "$repo/.git"
git -C "$repo" init -q -b main; git -C "$repo" add -A; git -C "$repo" -c core.hooksPath=/dev/null commit -qm one
git clone -q --bare "$repo" "$t/up.git"; git clone -q "$t/up.git" "$t/other"
git -C "$repo" remote add origin "$t/up.git"; git -C "$repo" fetch -q; git -C "$repo" branch -q -u origin/main
echo new > "$t/other/new.txt"; git -C "$t/other" add new.txt; git -C "$t/other" -c core.hooksPath=/dev/null commit -qm two; git -C "$t/other" push -q
echo x > "$repo/dirty.txt"; sh "$repo/plugins/chase/scripts/pull-setup.sh"; sleep 3
[ ! -e "$repo/new.txt" ] || fail "pulled into a clone with work in progress"
rm "$repo/dirty.txt"; sh "$repo/plugins/chase/scripts/pull-setup.sh"
for _ in 1 2 3 4 5 6 7 8 9 10; do [ -e "$repo/new.txt" ] && break; sleep 1; done
[ -e "$repo/new.txt" ] || fail "the session-start pull didn't arrive"
ok "a new session pulls updates, and leaves work in progress alone"
