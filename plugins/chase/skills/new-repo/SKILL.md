---
name: new-repo
description: Set up a new or existing repo of mine with my standard guards - no AI attribution, checks before a push, README kept current, squash-only PRs, branches deleted after merge. Use when I start a new project or ask to bring a repo up to my standards.
---

# Set up a repo my way

The files to copy are in `templates/` next to this file. Set up only a repo I name. If I say "all my repos",
show me the list and wait for my yes: some are off-limits.

1. **Look first.** If the repo has any of these files already, show the difference and keep what's specific to it.
2. **Copy the guards:**
   - `templates/githooks/*` to `.githooks/`, then `git update-index --chmod=+x .githooks/*` so they run on macOS and Linux
   - `templates/workflows/pr-text.yml` to `.github/workflows/`. It removes the footer cloud sessions add to every PR
     description, and fails on attribution anywhere else. Keep the job's name: `no-attribution` is a required check.
   - `templates/settings.json` to `.claude/settings.json`, merged into one that exists
   - `templates/CLAUDE.md` to `CLAUDE.md` if there isn't one, with every `<placeholder>` filled in or removed
3. **Add the quick checks** if the repo has a typecheck, linter or fast tests: put them in `.githooks/quick-checks`, a
   shell script the pre-push hook runs. Keep it under a minute, and have it say so and pass when nothing is installed.
4. **Turn the hooks on:** `git config core.hooksPath .githooks`, and put that command in the README's setup steps,
   since a clone doesn't carry it. In a cloud session, also set this clone's `user.name` and `user.email` to mine, from
   `git log` in another repo of mine: they start as Claude's.
5. **Test the guard** before the first real commit: a commit with a `Co-Authored-By: Claude` line must be refused.
6. **Keep CI quiet,** since every failed run emails me:
   - Give each check on pull requests `concurrency: { group: <name>-${{ github.event.pull_request.number || github.sha }},
     cancel-in-progress: true }`, so one commit never fails twice.
   - A workflow for trying something out starts by hand or from a PR label, never on every push. No macOS runners.
7. **GitHub settings, once the repo exists there.** Creating a repo, or making one public, waits for my yes.
   - `gh api -X PATCH repos/{owner}/{repo} -F delete_branch_on_merge=true -F allow_squash_merge=true -F allow_merge_commit=false -F allow_rebase_merge=false`
   - Protect `main`: pull request required, with `no-attribution` as a required check. Add the repo's other pull request
     checks to the list the same way, by job name. On a private repo this needs a paid plan, so skip it there and say so.

     ```sh
     gh api -X POST repos/{owner}/{repo}/rulesets --input - <<'JSON'
     {"name": "Protect main", "target": "branch", "enforcement": "active",
      "conditions": {"ref_name": {"include": ["~DEFAULT_BRANCH"], "exclude": []}},
      "rules": [{"type": "deletion"}, {"type": "non_fast_forward"},
       {"type": "pull_request", "parameters": {"required_approving_review_count": 0, "dismiss_stale_reviews_on_push": false,
        "require_code_owner_review": false, "require_last_push_approval": false,
        "required_review_thread_resolution": false, "allowed_merge_methods": ["squash"]}},
       {"type": "required_status_checks", "parameters": {"strict_required_status_checks_policy": false,
        "required_status_checks": [{"context": "no-attribution"}]}}]}
     JSON
     ```
8. **Report** what was added, what was already there, and anything only I can do.
