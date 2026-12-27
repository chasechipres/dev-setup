---
name: design-recap
description: Keep a list of the look, layout and wording choices you make that I didn't ask for, and recap them when you ask me to approve or merge. Use at the start of any change to what people see (a page, screen, component, 3D scene, style or text in the app), and again when you ask for my OK on it, even if I don't mention it.
---

# Recap the design choices you made

A screen takes many small choices that my request never mentions. I want to see yours before I approve it.

1. **While you build,** note each choice as you make it: what you picked, what else you considered, and why. Don't
   reconstruct the list at the end.
2. **When you ask for my OK,** put the recap in that same message, right above the question. If another Claude asks me for
   you, give it the recap to pass on word for word.
3. **If I change one,** fix it, then recap only what's different.

## The recap

I read it in a chat on my phone, so it's a list and not a table. One line each, what I'd notice first at the top, five at
most. Put any others in the pull request description and say how many there are.

> Design choices I made:
> - **Filters in a drawer:** keeps the list visible. Also considered a sidebar and a top row.
> - **Gray for sold-out sizes:** red looked like an error. Also considered hiding them.
>
> Should I merge it?

## What stays off it

- What I asked for, and what DESIGN.md or the screens already there settle.
- What nobody would notice, and options you never really weighed.
- A choice the project's rules say to ask me about first. Ask it before you build.

If nothing is left, say in one line that you made no design choices of your own.
