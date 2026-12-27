# CLAUDE.md

<One or two sentences: what this is and what it runs on.> See README.md for setup.

## Commands

<The few commands Claude needs: run, test, build.>

## Rules

- **No AI attribution** in commits, PR titles or PR descriptions. The commit-msg hook and the `pr-text` check refuse it.
  Cloud sessions add a footer to every PR description they write, and can't take it out: `pr-text` removes it by itself.
- **Turn the hooks on in a fresh clone:** `git config core.hooksPath .githooks`. In a cloud session, also set this
  clone's `user.name` and `user.email` to the ones in `git log`: they start as Claude's, and the hooks refuse that.
- **Don't push to find out whether something works.** The pre-push hook runs the quick checks, so failures show up there
  and not in my inbox. A workflow for trying something out starts by hand or from a PR label, never on every push.
- **Update README.md in the same commit** as any change to what this does or how to run it.
- **Branch and pull request for every change**, squash-merged, and only with my go-ahead.
- **Show your design choices.** While you build something people see, keep a list of the look, layout and wording choices I
  hadn't settled. End your report with it: each choice, the other options you considered, and why you picked this one.
  Keep it to what people would notice, and don't make up options you never weighed. <Remove this if there's nothing to look at.>
- <Rules only this project needs, each with the reason in the same line.>
