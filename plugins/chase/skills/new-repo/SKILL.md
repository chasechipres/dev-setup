---
name: new-repo
description: Set up a new or existing repo of mine with my standard guards - no AI attribution, README kept current, squash-only PRs, branches deleted after merge. Use when I start a new project or ask to bring a repo up to my standards.
---

# Set up a repo my way

The files to copy are in `templates/` next to this file. Never touch `ShallowBlue`.

1. **Look first.** If the repo has any of these files already, show the difference and keep what's specific to it.
2. **Copy the guards:**
   - `templates/githooks/*` to `.githooks/`, then `git update-index --chmod=+x .githooks/*` so they run on macOS and Linux
   - `templates/workflows/pr-text.yml` to `.github/workflows/`
   - `templates/settings.json` to `.claude/settings.json`, merged into one that exists
   - `templates/CLAUDE.md` to `CLAUDE.md` if there isn't one, with every `<placeholder>` filled in or removed
3. **Turn the hooks on:** `git config core.hooksPath .githooks`, and put that command in the README's setup steps,
   since a clone doesn't carry it.
4. **Test the guard** before the first real commit: a commit with a `Co-Authored-By: Claude` line must be refused.
5. **GitHub settings, once the repo exists there.** Creating a repo, or making one public, waits for my yes.
   - `gh api -X PATCH repos/{owner}/{repo} -F delete_branch_on_merge=true -F allow_squash_merge=true -F allow_merge_commit=false -F allow_rebase_merge=false`
   - Protect `main`: pull request required, with `no-attribution` as a required check.
6. **Report** what was added, what was already there, and anything only I can do.
