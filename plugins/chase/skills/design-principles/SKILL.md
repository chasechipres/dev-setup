---
name: design-principles
description: Write, use and check a project's principles - the few lasting rules that settle a choice my request leaves open, in the product, its look or its code. Use when I ask for principles or to check them, when a task leaves you a choice that matters and the project's rules don't settle it, and when I overrule a choice that a principle led you to.
---

# Decide the way I would

The principles belong to the project, not to this skill. They're in `docs/principles.md`, unless its CLAUDE.md names another
place. If there's no such file, go by CLAUDE.md, and add one only when I ask.

## Use them

1. **Before a choice that matters,** find the principle that settles it, follow it, and name it when you report.
2. **If none fits, or two disagree,** make the choice yourself when a later pull request could undo it, and tell me. Ask me when
   it changes what the project is for, contacts someone, or can't be undone.
3. **A principle is never my yes.** Merges, spending, installs, deletes and whatever else the project says to ask about still
   wait for me.

## Write them

1. **Start from what I've already decided:** the project's CLAUDE.md, DECISIONS.md or README, merged pull requests and what I've
   told you. Leave out general good advice. If nobody would argue the opposite, it settles nothing.
2. **Five to ten,** each with the rule, the reason, and a real choice it settled.
3. **Show me the list before you save it.** Mark a principle `(draft)` unless I said it myself or it's a rule in CLAUDE.md. A draft
   can back up a suggestion, but it doesn't settle a choice.
4. **Set aside about ten past choices of mine** that you don't use as sources. They're for the check below.
5. **Point to the file** from the project's CLAUDE.md in one line, so every session finds it.

> - **Few controls:** add one only if people can't do without it, because the first screen should be the thing itself.
>   Settled: the filter went in a drawer.
> - **Works offline (draft):** people use it on the train. Settled: the word list ships with the app.

## Check them

A principle can be wrong for months before anything looks broken, so try the list on choices I've already made.

- **When I ask for a check:** give a subagent the principles and the choices you set aside, without my answers or the project's
  files. Compare what it picks with what I picked, and give me the misses first.
- **When I overrule a choice a principle led you to,** say which one, and suggest one change to its wording. Do the same when I
  make the same correction twice and no principle covers it.
- **When one hasn't settled anything in a long time,** suggest dropping it.

A good result is a reason to suggest what you could decide without me next time. It takes effect only when I say so and it's
written in the project's rules.
