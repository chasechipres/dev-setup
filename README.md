# dev-setup

My development setup: the rules and skills I give Claude, the free cloud server it runs on, and how I occasionally code from my
phone. One repo, so every device I work from behaves the same, and so I have to write down why each rule exists.

**See [how I code from my phone](docs/workflow.md)** in flow charts, or [DECISIONS.md](DECISIONS.md) for the thinking behind the
rules.

## How I code from my phone

I do this occasionally, and this is what it looks like when I do.

```mermaid
flowchart TD
    ME(["Me, on my phone"])
    ME -->|"ask, and say merge"| PROJ["Claude Projects<br/>one per repo"]
    ME -->|"ask for<br/>anything else"| DUET["Claude Duet<br/>checks, reminders,<br/>server work"]
    DUET -->|"passes on<br/>what I ask"| PROJ
    ME -->|"restarts and sign-ins,<br/>over Tailscale"| SERVER
    PROJ -->|"code changes"| HELP["Cloud sessions<br/>one per task"]
    DUET --> HELP
    DUET -->|"what they<br/>can't do"| REPOS
    subgraph SERVER["Free Oracle server"]
        REPOS["repos<br/>GitHub work"]
        FP["fine-print<br/>my paper-trading bot,<br/>on a timer"]
    end
    HELP -->|"pull requests"| GH[("GitHub")]
    REPOS --> GH
    GH -->|"after a merge"| OUT["My website and<br/>Claude pages catch up"]
```

| When I want to | I use |
|---|---|
| Change a project | Its [Claude Project](docs/claude-projects.md), or Claude Duet, which passes it on. A cloud session drafts a pull request with the README updated, and I say merge |
| Do something on GitHub a cloud session can't | `repos`, a Claude session on my server |
| Keep something running all day | The server. [fine-print](https://github.com/chasechipres/fine-print), my paper-trading bot, runs there from a timer of its own, with no session to keep open, and saves its records to a private repo |
| Restart `repos` | SSH over Tailscale, then [`sessions restart`](docs/workflow.md#restarts) |
| Sign in to something on the server | Its desktop, in a browser tab |

[The workflow page](docs/workflow.md) has a chart for each part: where work goes, an ask to a merge, the bot's day, the ways into
the server, and restarts.

## What's here

| Path | What it is |
|---|---|
| [`home/CLAUDE.md`](home/CLAUDE.md) | My global rules, loaded in every project on every computer, with [Ponytail's](https://github.com/DietrichGebert/ponytail) one-page rules as the base |
| [`home/settings.json`](home/settings.json) | The few settings every device shares |
| [`plugins/chase/`](plugins/chase) | My own skills and hooks |
| [`plugins/forks/`](plugins/forks) | Other people's skills I use, with source, license and version in [`UPSTREAMS.tsv`](UPSTREAMS.tsv) |
| [`server/`](server) | `sessions`, the command that lists, starts and stops the server's Claude sessions, over SSH too, pulls their repos first, names them in the Claude app, runs `repos` where Claude remembers I trust it, and [starts them after a reboot](docs/oracle-cloud.md#keep-several-sessions-running) |
| [`docs/workflow.md`](docs/workflow.md) | How I occasionally code from my phone: what each piece is for, when I use it, and a flow chart for each part |
| [`docs/claude-projects.md`](docs/claude-projects.md) | How I run a repo as a Claude Project, how to move one there from a Duet channel, and the text to paste |
| [`docs/oracle-cloud.md`](docs/oracle-cloud.md) | The $0 cloud server my Claude sessions run on |
| [`DECISIONS.md`](DECISIONS.md) | Why each rule exists, and what went wrong first |

A project's own rules stay in that project, because that's where Claude reads them. Each shows a different kind of rule:

| Project | What its CLAUDE.md is about |
|---|---|
| [fine-print](https://github.com/chasechipres/fine-print/blob/main/CLAUDE.md) | An agent that reports while tested code decides |
| [whiteboard](https://github.com/chasechipres/whiteboard/blob/main/CLAUDE.md) | A coach that must hint and never solve |
| [playlist-porter](https://github.com/chasechipres/playlist-porter/blob/main/CLAUDE.md) | Invariants: nothing is written until the user confirms |
| [personal-website](https://github.com/chasechipres/personal-website/blob/main/CLAUDE.md) | Shipping to production through pull requests |

## How it reaches each device

```mermaid
flowchart LR
    R[("this repo<br/>main")]
    R -->|"claude.ai account<br/>syncs the plugins"| P["skills + hooks"]
    R -->|"git pull at session start"| G["global rules"]
    P --> PC["PC · Mac · server"]
    P --> C["cloud sessions · phone"]
    G --> PC
```

| Part | PC, Mac, server | Cloud sessions |
|---|---|---|
| Skills and hooks | yes | yes |
| Global rules | yes, after `install.sh` | no: they read only each repo's own CLAUDE.md |

**Once per account:** on claude.ai, Customize → Plugins → Add → Add marketplace, enter `chasechipres/dev-setup`, add
`chase` and `forks`, and turn on **Sync automatically**.

**Once per computer** (Git Bash on Windows):

```sh
git clone https://github.com/chasechipres/dev-setup && ./dev-setup/install.sh
```

It turns `~/.claude/CLAUDE.md` into one line that imports `home/CLAUDE.md`, adds the shared settings, and backs up
whatever it replaces. `./install.sh --check` says whether a device has drifted or its clone is behind. After that a hook
pulls this repo when a session starts or is resumed, so a merged change is live from the next session. If the clone can't
update, because it's on another branch, has uncommitted changes or its last pull failed, Claude is told when a session starts.

**What stays on each device:** logins, model, theme, permissions, session history, and anything that names a machine. So
does the list of repos Claude must never touch, in `~/.claude/rules/off-limits.md`, one line each. Claude Code loads that
file in every project, and `install.sh` says so when a device doesn't have it.

## Skills

| Skill | Use it to |
|---|---|
| `/chase:new-repo` | Give a repo my guards: no AI attribution, checks before a push, README kept current, squash-only PRs |
| `/chase:design-recap` | See the design choices Claude made on its own, and what else it considered, when I approve a UI change ([idea](https://x.com/trq212/status/2136923689232855137), by Thariq) |
| `/chase:design-principles` | Have Claude settle the choices I left open the way I would, and check that it does |
| `/chase:project-goals` | Say what "better" means for a project, with a number or a picture for each goal |
| `/chase:empirical-research` | Try a small test that could prove a big idea wrong before I build it |
| `/forks:drive-screen` | Let Claude click through an app or console that has no command line ([source](https://github.com/coleam00/skills)) |
| `/forks:grilling` | Question a plan in rounds until every decision is settled, before anything is built ([source](https://github.com/mattpocock/skills), by Matt Pocock) |
| `/forks:socratic-tutor` | Learn a topic by answering questions until I've mastered it, not by reading an explanation ([source](https://github.com/janestreet/agent_skills), by Jane Street) |
| `/forks:unslop` | Find what makes a screen look AI-made, agree on a direction, then fix it ([source](https://github.com/heydamir/unslop), by Damir Sokolovsky, CC BY 4.0) |
| `/forks:impeccable` | Design a screen, or critique, audit and polish one ([source](https://github.com/pbakaus/impeccable), by Paul Bakaus) |
| `/forks:security-audit` | Review one change for security holes, or audit a whole repo ([source](https://github.com/cloudflare/security-audit-skill), by Cloudflare) |

The three after `design-recap` work together ([idea](https://x.com/poteto/status/2137630422595231887), by lauren). The skills say
how to write and use principles and goals. The principles and goals themselves stay in each project, in `docs/principles.md` and
`docs/goals.md`.

Claude can also start these by itself when a request fits. `unslop` has optional scripts that need Playwright, and ffmpeg
for video. Nothing here installs either. `security-audit` needs Node. Reviewing one change takes one agent, and a full audit
can take 50 or more, so it asks first. It also asks before its dependency check sends package names to public services.

`impeccable` downloads its engine, a program of about 30 MB, from its GitHub releases to `~/.impeccable/` the first time it's
used on a device, and checks it against a list in the skill's folder. The engine looks for updates once a day, and asks once
before it uses its online design catalog or shares anonymous usage. I left out its hooks, which check every edit, so don't run
`npx impeccable install`: it offers them again.

I don't keep a `commands/` folder: Claude Code has merged commands into skills, and a skill is still run with `/name`.

### Copying in someone else's skill

```sh
scripts/fork.sh add owner/repo path/to/skill "why I use it"
scripts/fork.sh check        # has the source changed?
scripts/fork.sh update plugins/forks/skills/NAME
```

An update keeps my edits and lands as a diff I read first, because a skill is instructions that run with my permissions.

## Changing it

Branch, pull request, squash merge. `scripts/test.sh` runs the installer, hooks and `fork.sh` in a throwaway home folder,
and CI runs it on Linux and Windows. `scripts/check-private.sh` keeps addresses and account ids out, and gitleaks keeps
keys out. Both run in CI, and before each commit where gitleaks is installed. CI runs shellcheck too. `server/test.sh` checks
`sessions` with stand-ins for Claude; it needs tmux and systemd, so run it on the server. This repo uses the
attribution hooks and check it hands to the others; `install.sh` turns the hooks on, and in a clone without it,
`git config core.hooksPath .githooks` does.

My own files are [MIT licensed](LICENSE). Copied files keep their authors' licenses.
