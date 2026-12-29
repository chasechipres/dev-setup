---
name: project-goals
description: Write down and use how a project measures success, overall and for each of its parts, so "better" has a meaning you can check. Use when I ask for goals or what good looks like, before you plan a feature, and before you ask me to merge a change that could make something slower, bigger, costlier or harder to use.
---

# Know what better means

The goals belong to the project, not to this skill. They're in `docs/goals.md`, unless its CLAUDE.md names another place. If
there's no such file, go by what its README and CLAUDE.md say, and add one only when I ask.

## Write them

1. **One sentence first:** what the project is for, and for whom.
2. **About eight goals at most:** a few for the whole, and one for each part that can fail by itself, like loading, search or the
   API.
3. **Give each goal** a way to check it, where it stands today, and the line it must hold.
4. **Measure today for real.** A number comes with its date and the machine. Run the quick checks the project already has. Ask
   me before a long speed test, and write "not measured yet" for the rest. Never estimate one.
5. **Where a number would mislead,** say what to look at instead: before and after pictures from the same spot, or something a
   new person can finish without help.
6. **The lines are mine to set.** Suggest them, and mark each `(draft)` until I confirm it. A limit the project's checks already
   enforce counts as confirmed.
7. **Show me before you save it,** as a list in the chat. In the file it can be a table. Then point to the file from the project's
   CLAUDE.md in one line.

> *A made-up recipe app: find something to cook tonight, for people in a hurry.*
>
> | Goal | Check | Today | Must hold |
> |---|---|---|---|
> | Opens fast | `npm run size` | 240 KB, May 3, CI | 300 KB or less |
> | Search keeps up on a phone | frame times on my phone | not measured yet | 60 a second (draft) |
> | Easy to start | a new person finds a recipe without help | yes, May 1, one person | yes |

## Use them

- **Before you build a feature,** say which goal it serves. If it serves none, say that too.
- **When you ask me to merge,** name only the goals the change could move, and which way. The project's usual checks are enough
  for that, so a small change needs no new measurements.
- **If it helps one goal and hurts another,** show me both sides in the question. Once I've seen them, "merge it" is my answer.
- **Never move a line to let a change pass,** or change how something is measured in the same pull request.
- **When a check you ran anyway shows a new number,** update "today" in the same pull request.
