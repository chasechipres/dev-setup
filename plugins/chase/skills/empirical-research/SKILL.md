---
name: empirical-research
description: Hold a big idea against the project's principles and goals, then try the smallest test that could prove it wrong, before anything is built. Use when I'm weighing a new engine, framework or main library, a new main feature or a redesign, or ask "should we" about one. Not for bug fixes, small changes, or work I've already told you to build.
---

# Test a big idea before you build it

Big means an engine, framework or library the project would be built on, a new main feature, or a redesign. If it's smaller than
that, do the task the usual way. If I've already told you to build it, do step 2, tell me in a line if it breaks something, and
build it.

1. **Write the question first:** what would be better if the idea works, and which result would make us drop it. Decide that
   before you see any numbers.
2. **Hold it against the project's principles and goals** (`docs/principles.md` and `docs/goals.md`, or where its CLAUDE.md
   says). If there are none, use its README and CLAUDE.md. If the idea breaks one, stop and tell me.
3. **Look up what's known:** what this repo already tried, then the source's own docs and issues. Someone's claim is a lead,
   not a result. If this settles it, answer me and skip the test.
4. **Try the smallest thing that could prove it wrong,** on a branch of its own with no pull request. Measure today's version
   and the new one the same way on the same machine, and repeat a number that jumps around.
5. **Report, then wait.** I read it on my phone, so keep it short: what you tried, what came out, the goals it helps or hurts,
   what you couldn't test, and whether you'd build it, change it or drop it.
6. **Building it takes my yes.** Then start again from `main`, because test code is for learning. Either way, note the result in
   the project's record of decisions, if it has one, and ask in the same message to delete the test branch.

## What still holds during a test

- **A test needs the same yes as the real thing.** Ask before you install something new, spend money, publish, or send anything
  of mine to a service. Get everything else ready first.
- **Some of my repos say not to benchmark, or compare old and new, unless I ask.** When I'm weighing a big idea, that's me asking,
  for that idea only. For all other work that rule stands.
- **If the idea is yours,** finish what you're doing and suggest it in one line at the end. Don't test it until I say so.
- **Say where you measured.** A cloud computer's timing is never a phone's, and one run is one run.
- **"It didn't work" is a good result.** So is "I couldn't tell". Don't dress up either one.
