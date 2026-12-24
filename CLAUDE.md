# CLAUDE.md

This repo is my Claude Code setup, used live by every device I have. See README.md for the layout.

- `home/CLAUDE.md` loads in every session everywhere, so each line has to earn its place. Put the reason in DECISIONS.md.
- Write this repo as public. No IP addresses, tailnet names, account ids, emails or keys: use a placeholder.
- A skill of mine goes in `plugins/chase/skills/`. Someone else's is copied in with `scripts/fork.sh`, never by hand.
- Don't add a `version` to the plugins: without one, every merged commit reaches my devices.
- Run `scripts/test.sh` and `scripts/check-private.sh` before a pull request, and update README.md in the same commit.
