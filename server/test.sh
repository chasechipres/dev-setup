#!/bin/bash
# Checks `sessions` with stand-ins for claude, on its own tmux socket. Touches no real session.
set -u; here=$(dirname "$(realpath "$0")"); T=$(mktemp -d "$HOME/sessions-test.XXXX"); fails=0
export SESSIONS_CONF=$T/conf SESSIONS_SOCKET=sessions-test SESSIONS_CLAUDE=$T/claude SESSIONS_PAUSE=0
unset TMUX TMUX_PANE
s() { "$here/sessions" "$@"; }
ok() { if eval "$2"; then echo "ok    $1"; else echo "FAIL  $1"; fails=$((fails + 1)); fi; }
trap 'tmux -L sessions-test kill-server 2>/dev/null; rm -rf "$T"; sleep 1; systemctl --user stop sessions-test.slice; rm -f "/tmp/tmux-$(id -u)/sessions-test"; systemctl --user revert sessions-test.slice 2>/dev/null' EXIT
printf '#!/bin/bash\necho "$PWD|$*" >> %s/calls\nwhile :; do sleep 1; done\n' "$T" > "$T/claude"; chmod +x "$T/claude"
mkdir "$T/a" "$T/b" "$T/c"
printf '# note\na chat %s/a claude-sonnet-5-6\nb phone %s/b\n#off chat %s/c\nbot1 bot %s/c\n' "$T" "$T" "$T" "$T" > "$T/conf"
s start a > /dev/null; s start b > /dev/null; sleep 3
ok "chat gets its folder and model" 'grep -qx "$T/a|--model claude-sonnet-5-6 --permission-mode auto --name a on oracle vm" "$T/calls"'
ok "phone runs Remote Control in its folder" 'grep -q "^$T/b|remote-control --spawn worktree --capacity 2" "$T/calls"'
ok "list shows both running" '[ "$(s | grep -c " running ")" = 2 ]'
ok "a second start is refused" '! s start a 2> /dev/null'
printf 'a2 chat %s/a\n' "$T" >> "$T/conf"
ok "a second session in the same folder is refused" 's start a2 2>&1 | grep -q "already running in"'
# shellcheck disable=SC2034 # ok reads pid inside its quotes
pid=$(pgrep -f "$T/claude --model")
ok "sessions share the memory limit" 'grep -q "/sessions-test.slice/" "/proc/$pid/cgroup" && [ "$(systemctl --user show sessions-test.slice -p MemoryMax --value)" = 3221225472 ]'
s restart a > /dev/null; sleep 3
ok "restart gives a new process" '[ -n "$(pgrep -f "$T/claude --model")" ] && [ "$(pgrep -f "$T/claude --model")" != "$pid" ]'
ok "stopping it from inside is refused" '! TMUX_PANE=$(tmux -L sessions-test display -p -t a "#{pane_id}") s stop a 2> /dev/null'
s stop a > /dev/null
ok "stop leaves nothing behind" '! pgrep -f "$T/claude --model" > /dev/null && s | grep -q "^a .*stopped"'
tmux -L sessions-test new-session -d -s bot1 -c "$T/c" "$T/claude"
ok "the bot can't be stopped without a person" '! s stop bot1 < /dev/null 2> /dev/null && tmux -L sessions-test has-session -t bot1'
env -i HOME="$HOME" PATH=/usr/bin:/bin SESSIONS_CONF="$SESSIONS_CONF" SESSIONS_SOCKET=sessions-test SESSIONS_CLAUDE="$T/claude" SESSIONS_PAUSE=0 "$here/sessions" up > /dev/null 2>&1; sleep 2  # as cron runs it
ok "up starts what's stopped, skips what's off" 's | grep -q "^a .*running" && ! s | grep -q "^#\?off "'
ok "off-limits and fine-print repos are refused" '! s add ShallowBlue 2> /dev/null && ! s add fine-print 2> /dev/null'
g() { git -c user.name=t -c user.email=t@example.com -c init.defaultBranch=main "$@"; }
mkdir -p "$T/up" "$T/w" "$T/w/mine"; g init -q "$T/seed"; g -C "$T/seed" commit -q --allow-empty -m one
for r in clean dirty ahead gone ShallowBlue mine/bot; do g clone -q --bare "$T/seed" "$T/up/$(basename $r).git"; g clone -q "$T/up/$(basename $r).git" "$T/w/$r"; g -C "$T/seed" push -q "$T/up/$(basename $r).git" HEAD:main; done
old=$(g -C "$T/seed" rev-parse HEAD); g -C "$T/seed" commit -q --allow-empty -m two; new=$(g -C "$T/seed" rev-parse HEAD)
for r in clean dirty ahead ShallowBlue bot; do g -C "$T/seed" push -q "$T/up/$r.git" HEAD:main; done
touch "$T/w/dirty/x"; g -C "$T/w/ahead" commit -q --allow-empty -m mine; mv "$T/up/gone.git" "$T/up/moved"
printf 'w chat %s/w\nother bot %s/w/mine\n' "$T" "$T" >> "$T/conf"
out=$(s start w); at() { [ "$(g -C "$T/w/$1" rev-parse HEAD)" = "$2" ]; }
# shellcheck disable=SC2034 # ok reads these inside its quotes
unused="$old $new $out"
ok "a start pulls a clean repo" 'at clean $new'
ok "uncommitted and unpushed work is left alone and named" 'at dirty $old && grep -q "skipped .*/dirty: uncommitted" <<< "$out" && grep -q "skipped .*/ahead: work not on" <<< "$out"'
ok "a failed pull shows, and the session still starts" 'grep -q "NOT UPDATED .*/gone:" <<< "$out" && grep -q "^started w" <<< "$out"'
ok "off-limits repos and other sessions' folders are left alone" 'at ShallowBlue $old && at mine/bot $old && ! grep -qE "ShallowBlue|mine" <<< "$out"'
# fp and repos start as the server starts them, with stand-ins for the bot's own commands too
mkdir -p "$T/bin" "$T/fp" "$T/r"; for c in claude git uv; do printf '#!/bin/sh\n' > "$T/bin/$c"; chmod +x "$T/bin/$c"; done
printf '#!/bin/sh\nprintf "[%%s]" "$@" >> %s/named\necho >> %s/named\n' "$T" "$T" > "$T/once"; chmod +x "$T/once"
printf 'fp bot %s/fp\nrepos chat %s/r claude-opus-5-6\n' "$T" "$T" > "$T/conf2"
talks=$HOME/.claude/projects/$(sed 's/[^A-Za-z0-9]/-/g' <<< "$T/r")
named() { PATH=$T/bin:$PATH SESSIONS_CONF=$T/conf2 SESSIONS_CLAUDE=$T/once s run "$1" > /dev/null; tail -1 "$T/named"; }
ok "the bot gets its name, and still its prompt" 'named fp | grep -qF -- "[--name][fine-print on oracle vm][Do the run"'
ok "repos gets its name on a new conversation" 'named repos | grep -qxF -- "[--model][claude-opus-5-6][--permission-mode][auto][--name][claude-box on oracle vm]"'
mkdir -p "$talks"; touch "$talks/x.jsonl"
ok "repos gets its name when it goes on with the last one" 'named repos | grep -qxF -- "[--continue][--model][claude-opus-5-6][--permission-mode][auto][--name][claude-box on oracle vm]"'
rm -r "$talks"
# A chat for the home folder runs one folder of its own down, with a stand-in home. A chat anywhere else is checked above.
printf '#!/bin/sh\nprintf "[%%s]" "$PWD" "$@" >> %s/named\necho >> %s/named\n' "$T" "$T" > "$T/once"
printf 'repos chat ~ claude-opus-5-6\n' > "$T/conf2"; H=$T/home; slug=$(sed 's/[^A-Za-z0-9]/-/g' <<< "$H")
mkdir -p "$H/.claude/projects/$slug"; touch "$H/.claude/projects/$slug/x.jsonl"
home() { HOME=$H named repos; }
notes="[--settings][{\"autoMemoryDirectory\":\"$H/.claude/projects/$slug/memory\"}]"
# shellcheck disable=SC2034 # ok reads this inside its quotes
rest="${notes}[--model][claude-opus-5-6][--permission-mode][auto][--name][claude-box on oracle vm]"
ok "a chat for the home folder runs in its own folder, with the home folder's notes" 'home | grep -qxF -- "[$H/sessions/repos]$rest"'
mkdir -p "$H/.claude/projects/$slug-sessions-repos"; touch "$H/.claude/projects/$slug-sessions-repos/x.jsonl"
ok "and goes on with the conversation moved there" 'home | grep -qxF -- "[$H/sessions/repos][--continue]$rest"'
mkdir -p "$H/.claude/rules" "$H/code"; echo ShallowBlue > "$H/.claude/rules/off-limits.md"; g clone -q "$T/up/clean.git" "$H/code/clean"; g -C "$H/code/clean" reset -q --hard "$old"
# shellcheck disable=SC2034 # ok reads this inside its quotes
out=$(HOME=$H SESSIONS_CONF=$T/conf2 SESSIONS_CLAUDE=$T/once s start repos)
ok "and still pulls the repos in the home folder" '[ "$(g -C "$H/code/clean" rev-parse HEAD)" = "$new" ] && grep -q "up to date: .*/code/clean" <<< "$out"'
echo "$fails failed"; [ $fails = 0 ]
