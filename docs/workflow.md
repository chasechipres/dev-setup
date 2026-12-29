# How I code from my phone

Occasionally I code from my phone, and this is how. I ask for a change in one app, Claude drafts it in the cloud or on my free
server, and nothing merges until I say so. This page is what each piece is for, when I use it, and what happens in between. How to
set the server up is in [the server guide](oracle-cloud.md), and why my rules exist is in [DECISIONS.md](../DECISIONS.md).

Each of my projects has [a Claude Project](claude-projects.md) of its own. Duet is where I ask for everything else.

[The pieces](#the-pieces) · [Where work goes](#where-a-piece-of-work-goes) · [From an ask to a merge](#from-an-ask-to-a-merge)
· [fine-print](#the-bot-that-never-stops) · [Getting into the server](#getting-into-the-server) · [Restarts](#restarts)
· [What runs without me](#what-runs-without-me)

## The pieces

| Piece | What it's for | When I use it |
|---|---|---|
| [Claude Duet](https://claude.com/product/claude-duet) | Where I ask for anything, and where my reminders and the checks that aren't about one project run. It passes a change on to the project's own Claude Project | When I code from my phone |
| [Claude Projects](claude-projects.md) | One per repo, so its history and decisions stay together. A coordinator takes what I ask and starts a session for each task | To change a repo, and to say merge |
| Cloud helpers | Claude sessions, one per task. A Project calls them threads. Each works on a fresh copy of the repo and opens a pull request | For the code changes I ask for |
| [Free Oracle server](oracle-cloud.md) | A computer that never sleeps, with my logins on it | For what has to stay on, or needs those logins |
| `repos`, a session on the server | Repo and GitHub work that a cloud helper can't do | Repo settings, stuck merges, old branches, the server itself |
| [fine-print](https://github.com/chasechipres/fine-print), on the server | My paper-trading bot. A timer starts its runs, with no session open | It runs by itself. I don't make code changes there |
| [`sessions`](../server/sessions) | One command that lists, starts, stops and restarts the sessions on the server. `repos` is the only one I keep | After a change it has to load, or when it's stuck |
| [Remote Control](https://code.claude.com/docs/en/remote-control) | Opens a session on the server from the Claude app | To talk to `repos` myself. It's listed as "claude-box on oracle vm" |
| [Tailscale](https://tailscale.com/) | A private network between my own devices | To reach the server's desktop, and SSH, from anywhere |
| SSH | A terminal on the server, with a key and never a password | To restart `repos`, or see how the bot is doing |
| Browser desktop | The server's screen in a browser tab, through [Guacamole](https://guacamole.apache.org/) | When something on the server needs a sign-in |
| GitHub | Where every change is reviewed, checked and kept | I read the pull request and say merge |
| This repo | My rules, skills and guards, shared by every device I use | When I want Claude to work differently from now on |

## Where a piece of work goes

From my phone, I start in Duet or in the repo's Project. I only go to the server myself for the two things on the right.

```mermaid
flowchart TD
    Q{"What do I need?"}
    Q -->|"a change to a project"| D["Ask in its Project,<br/>or in Duet"]
    Q -->|"a check or a reminder"| T["Duet or its Project,<br/>on a schedule"]
    Q -->|"a restart"| S["SSH, then sessions"]
    Q -->|"a sign-in on the server"| B["Browser desktop"]
    D --> H["A cloud helper does it"]
    H --> C{"Is it blocked<br/>on a step?"}
    C -->|"no"| P["Pull request"]
    C -->|"yes"| R["repos, on the<br/>server, does it"]
    R --> P
```

**Why helpers first:** each starts from a clean copy, several can work at once, and none of them can touch the server. **Why the
server at all:** a helper can't change a repo's settings or delete a branch, and it's gone when its task ends.

## From an ask to a merge

```mermaid
flowchart TD
    A["I ask in its Project,<br/>or in Duet"] --> W["A helper drafts<br/>code, README<br/>and docs"]
    W --> K{"Checks pass?"}
    K -->|"no"| W
    K -->|"yes"| M{"I read it.<br/>Merge?"}
    M -->|"not yet"| W
    M -->|"yes"| S["Squash merge,<br/>branch deleted"]
    S --> L["Live site updates,<br/>if it has one"]
    S --> V["My website's description<br/>of the project"]
    S --> G["Its Claude page,<br/>if it has one"]
```

- **I say merge in the Project,** even when I asked in Duet.
- **README and docs go in the same pull request** as the change, so they're never a version behind.
- **The checks** are the project's own tests, plus the guard against AI attribution that [`new-repo`](../plugins/chase/skills/new-repo)
  gives every repo.
- **After the merge, the places people see catch up:** if the change makes them out of date, I have Claude update the project's
  description on [my website](https://chasechipres.com) and its Claude page, the version that runs inside Claude.

## The bot that never stops

fine-print trades on paper: real prices, no real money. A timer on the server starts its three runs each trading day, and no session has to stay open.

```mermaid
flowchart TD
    PUB[("public repo<br/>code and rules")] -->|"pull before every run"| FP
    subgraph FP["fine-print, started by a timer on the server"]
        N["Morning<br/>find and read company news"] --> T["Afternoon<br/>decide, then paper trades"]
        T --> E["After the close<br/>record the day"]
    end
    FP -->|"save records"| PR[("private repo")]
```

- **Two repos on purpose:** the code is public. Every run saves the bot's own records to a private repo, and never commits to the public one.
- **Code changes come from outside:** they go through a pull request, like any project's, and the next run pulls them, rules included. Nothing needs a restart.
- **The timer comes back by itself** after a reboot, and does a run it missed that day. Looking in on it, and stopping it, are in
  [fine-print's cloud notes](https://github.com/chasechipres/fine-print/blob/main/docs/cloud.md#day-to-day).
- **It's not a session.** Opening one that does the runs too would do each of them twice, so `sessions` won't start one.

## Getting into the server

Three ways in, from least to most effort. I use the first one that will do.

```mermaid
flowchart TD
    Q{"What do I need<br/>on the server?"}
    Q -->|"talk to a session"| RC["Remote Control<br/>in the Claude app"]
    Q -->|"restart one, or see<br/>why something's quiet"| SSH["SSH with my key"]
    Q -->|"sign in to something"| GD["Browser desktop"]
    SSH --> TS["Tailscale,<br/>my devices only"]
    GD --> TS
    RC --> BOX["Oracle server"]
    TS --> BOX
```

| Way in | Why it exists |
|---|---|
| Remote Control | Works from any phone with the Claude app, and needs no network setup |
| SSH | The quickest way to restart a session, and it works when Claude itself doesn't |
| Browser desktop | Claude's own sign-in and most others open a browser, so the server needs one I can see. No port is open for it |

Claude's sign-in on the server runs out after a few weeks, so I renew it by hand in the browser desktop before then.

## Restarts

```mermaid
flowchart TD
    ME["I type<br/>sessions restart repos"] --> R1["Pull its repos,<br/>skip unfinished work"]
    BOOT["The server reboots"] --> UP["sessions up<br/>starts repos"]
    BOOT --> T["fine-print's timer<br/>comes back by itself"]
    UP --> R1
    R1 --> R2["Go on with the<br/>last chat"]
```

| When | What I do |
|---|---|
| fine-print's code or rules changed | Nothing. Its next run pulls them |
| I want `repos` on new rules or another model | `sessions restart repos`, after `sessions edit` for the model |
| A session is stuck | Look at it over SSH first, then restart that one |
| Monthly updates | Update and reboot the server, not during one of the bot's runs. `repos` and the timer should come back by themselves; I haven't tested that with a real reboot yet |

`repos` starts without a question, because it runs in a folder I told Claude to trust once. After a long break Claude can still ask
whether to resume a long conversation, and it waits for me there.

A restart pulls first, so Claude starts on current code, and it names any repo it had to skip. It leaves fine-print's folder to
the bot. It also sets the session's name in the Claude app. The exact commands are in [the server guide](oracle-cloud.md#keep-several-sessions-running).

## What runs without me

| How often | What | Where |
|---|---|---|
| Three times each trading day | fine-print's runs | A timer on the server |
| Every trading day, after the close | What fine-print did on paper that day | Duet |
| Every week | Did a skill I copied change at its source? | Duet |
| Every week | How is fine-print doing? | Its Project |
| Every week | Is three.js ready for canyon-sim's next step? | Its Project |

The checks only look and tell me, and the bot can only trade on paper. Anything that needs a change waits for me.
