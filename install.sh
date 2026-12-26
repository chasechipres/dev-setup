#!/usr/bin/env bash
# shellcheck disable=SC2088 # the ~ in an import line is for Claude Code to expand, not the shell
# Point this device's ~/.claude at this repo. Safe to run again. On Windows, run it in Git Bash.
#   ./install.sh           set up or repair this device (anything replaced is backed up first)
#   ./install.sh --check   only report what differs; changes nothing, exits 1 if something does
set -euo pipefail

check=0
case "${1:-}" in
  --check) check=1 ;;
  "") ;;
  *) echo "usage: ./install.sh [--check]" >&2; exit 2 ;;
esac

repo=$(cd "$(dirname "$0")" && pwd)
native=$(cd "$repo" && { pwd -W 2>/dev/null || pwd; }) # C:/... in Git Bash, which programs outside it need
conf="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
backup="$conf/backups/dev-setup-$(date +%Y%m%d-%H%M%S)"
differs=0
unfinished=0

say() { printf '%-10s %s\n' "$1" "$2"; }
save() { if [ -e "$1" ]; then mkdir -p "$backup" && cp -p "$1" "$backup/" && say "backed up" "$backup/$(basename "$1")"; fi; }

# 1. Global rules. ~/.claude/CLAUDE.md becomes one import line, so a git pull is all it takes to update them.
#    An import, not a symlink: Windows needs Developer Mode or an administrator to make symlinks.
case "$repo" in
  "$HOME"/*) path="~/${repo#"$HOME"/}" ;;
  *) path=$native ;;
esac
line="@${path// /\\ }/home/CLAUDE.md" # a space in an import path needs a backslash
rules="$conf/CLAUDE.md"
if [ -f "$rules" ] && [ "$(tr -d '\r' < "$rules")" = "$line" ]; then
  say "ok" "$rules imports this repo"
elif [ $check = 1 ]; then
  say "differs" "$rules doesn't import this repo"; differs=1
else
  mkdir -p "$conf"; save "$rules"
  printf '%s\n' "$line" > "$rules"
  say "wrote" "$rules"
fi

# 2. Shared settings. Only the keys in home/settings.json are set; everything else on this device stays as it is.
py=()
for c in python3 python "uv run --no-project python"; do
  read -ra try <<< "$c"
  if "${try[@]}" -c "" >/dev/null 2>&1; then py=("${try[@]}"); break; fi
done
settings="$conf/settings.json"
if [ ${#py[@]} -eq 0 ]; then
  say "skipped" "settings: no Python found, so add the keys in home/settings.json to $settings by hand"; differs=1; unfinished=1
else
  merge='
import json, os, sys
shared, mine, write = sys.argv[1], sys.argv[2], sys.argv[3] == "write"
want = json.load(open(shared, encoding="utf-8"))
have = json.load(open(mine, encoding="utf-8")) if os.path.exists(mine) else {}
if all(have.get(k) == v for k, v in want.items()):
    sys.exit(0)
if not write:
    sys.exit(3)
have.update(want)
with open(mine, "w", encoding="utf-8", newline="\n") as f:
    json.dump(have, f, indent=2, ensure_ascii=False)
    f.write("\n")
'
  rc=0; "${py[@]}" -c "$merge" "$repo/home/settings.json" "$settings" look || rc=$?
  if [ $rc = 0 ]; then
    say "ok" "$settings has the shared keys"
  elif [ $rc != 3 ]; then
    say "stopped" "$settings isn't valid JSON; fix it and run this again"; exit 1
  elif [ $check = 1 ]; then
    say "differs" "$settings is missing shared keys"; differs=1
  else
    save "$settings"
    "${py[@]}" -c "$merge" "$repo/home/settings.json" "$settings" write
    say "wrote" "$settings"
  fi
fi

# 3. Remember where this clone is, for the plugin's session-start pull.
if [ "$(git config --global dev-setup.dir || true)" = "$native" ]; then
  say "ok" "git knows where this clone is"
elif [ $check = 1 ]; then
  say "differs" "git doesn't know where this clone is"; differs=1
else
  git config --global dev-setup.dir "$native"
  say "wrote" "git config --global dev-setup.dir"
fi
if [ $check = 1 ]; then # is this clone getting updates?
  branch=$(git -C "$repo" branch --show-current)
  if [ "$branch" != main ]; then
    say "differs" "this clone is on ${branch:-no branch}, and only main is updated"; differs=1
  elif [ -n "$(git -C "$repo" status --porcelain)" ]; then
    say "differs" "this clone has uncommitted changes, so it isn't updated"; differs=1
  elif ! GIT_TERMINAL_PROMPT=0 git -C "$repo" fetch -q 2>/dev/null; then
    say "differs" "this clone can't reach GitHub, so it may be old"; differs=1
  elif [ "$(git -C "$repo" rev-list --count 'HEAD..@{u}')" != 0 ]; then
    say "differs" "this clone is behind GitHub: git -C \"$repo\" pull --ff-only"; differs=1
  else
    say "ok" "this clone is up to date"
  fi
fi

# 4. The repos Claude must never touch are listed on the device, because this repo names none of them.
limits="$conf/rules/off-limits.md"
if [ -s "$limits" ]; then
  say "ok" "$limits lists the off-limits repos"
else
  say "missing" "$limits: list the repos Claude must never touch there, one line each"; differs=1
fi

if [ $check = 1 ]; then exit $differs; fi
git -C "$repo" config core.hooksPath .githooks || { say "skipped" "this clone's git hooks: git couldn't turn them on"; unfinished=1; }
if [ $unfinished = 1 ]; then echo "Not finished: fix what's skipped above and run this again." >&2; exit 1; fi
echo "Done. New Claude Code sessions on this device use these rules."
