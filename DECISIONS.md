# Why each rule exists

Newest first. Each entry is what happened, what I decided and what it costs me. If an entry stops being true, I change
the rule and say so here instead of deleting the entry.

## A Claude Project per repo (December 2026)

**What happened:** my repos ran in Duet channels. Claude Projects give a repo a coordinator, threads and settings of its own. I tried
it on canyon-sim first: one small change, asked for in Duet, came back as a pull request with pictures, and merged only when I said
so in the Project.

**Decided:** canyon-sim, apartment-designer, whiteboard, playlist-porter and personal-website each have a Project.
[The guide](docs/claude-projects.md) says how to set one up, and what to paste. fine-print stays in Duet, because its merges reach a
bot that runs by itself, and its checks depend on Duet channels passing work to each other. An old channel is archived and not deleted, once nothing runs there and the Project has what it needs.

**Cost:** two apps, since checks, reminders and fine-print stay in Duet. A Project's threads skip the hooks in a repo's settings, so I
lean harder on the checks GitHub requires. And one task is a small trial, so the guide lists what it didn't cover.

## Principles, goals and a test before a big idea (December 2026)

**What happened:** I saw [a post by lauren](https://x.com/poteto/status/2137630422595231887) about working with three skills:
design principles, project goals and empirical research. Next to that, my own setup had rules but a gap: canyon-sim had a download
limit, and nothing that said what "good" means for its speed, its look or its animals. I found no published copy of lauren's
skills, so there was nothing to fork.

**Decided:** I wrote my own three from the idea. They say how to write and use principles and goals, and each project keeps its own
in `docs/`, because a principle for one can be wrong for another. The post is about agents that decide more by themselves. Mine still
need my yes for everything they needed it for before, and I loosen that one kind of choice at a time, in a project's own rules.

Several of my repos say not to benchmark or compare versions unless I ask. The research skill counts my weighing a big idea as
asking, for that idea only. For everything else the rule stands.

**Cost:** two more files to keep true in each project that uses them, and a big idea waits for its test before anything is built.

## `repos` runs in a folder of its own (December 2026)

**What happened:** `repos` ran in my home folder, and after every restart it stopped at "Trust this folder?". Claude never saves a
yes for a home folder, on purpose, so a reboot would have left `repos` waiting for me.

**Decided:** it runs in `~/sessions/repos`, which I trust once. I didn't add the home folder back with `--add-dir`, since that asks
at every start too, or look for a way past the question. My global rules, skills and off-limits list load there the same.

**Cost:** `~/sessions/repos` is all that Claude's auto mode takes as its own, so it checks each edit to a repo first. That's slower,
and it can say no where it didn't before.

## Claude recaps the design choices it made (December 2026)

**What happened:** a screen takes many small choices that my request never mentions, and nothing made Claude say which ones it
had settled. I saw [a prompt from Thariq](https://x.com/trq212/status/2136923689232855137) that has it keep a list while it
works, and hand it over at the end with the other options it considered.

**Decided:** it's a skill, [`design-recap`](plugins/chase/skills/design-recap), and the recap comes with the question to merge,
where I can still say no. A skill reaches cloud sessions too, so no project needs its own copy.

**Cost:** Claude decides when a skill fits, so it can miss one where a rule in every project would not. And the reasons are its
own account of what it did, so the screen still gets a look.

## Two rules no project can loosen, and old rules speak up (December 2026)

**What happened:** an audit of this repo found that "a project's own CLAUDE.md wins" also covered AI attribution and the
off-limits repos, and that a device whose clone had stopped updating kept its old rules without a word.

**Decided:** those two rules hold everywhere, and a project can still change the rest. The session-start hook tells Claude when
the clone can't update. Ponytail's closing lines are now only for replies that changed something, as a rule of mine, so its
file stays an unedited copy.

**Cost:** a session started while I'm editing this repo on a branch hears that its rules may be old.

## Ponytail replaces the Karpathy guidelines (December 2026)

**What happened:** I found Ponytail in a video about Claude skills. It covers the same ground as the guidelines I started
from, keeping changes small, and adds what to do first: reuse what the codebase has, fix a bug at its root, leave a test.

**Decided:** its one-page rules file replaces the guidelines, unchanged, in the same place. I left out its plugin, which adds
hooks at the start of a session, on every prompt and on every subagent.

**Cost:** the old rules said to ask when a request is unclear, and these build the smallest version instead. They also drop
"leave unrelated code alone" and "plan each step with its check". When I want the questions first, I run `/forks:grilling`.

## The off-limits list stays on the device (December 2026)

**What happened:** one of my global rules named an old repo Claude must never touch. That's worth a rule on every computer,
and nobody else's business.

**Decided:** the rule is here and the names aren't. Each device lists them in `~/.claude/rules/off-limits.md`, which
Claude Code loads by itself. Where that file is missing, Claude may only change repos I name.

**Cost:** one file to make by hand on each computer. `install.sh` checks for it, but can't fill it in.

## CI fixes the footer instead of failing on it (December 2026)

**What happened:** Claude's cloud sessions add a "Generated by" footer to every pull request description they write. My
settings don't reach it, and a session that takes it out finds it added again. My check failed on every one of those pull
requests and emailed me each time: 84 of about 130 failure emails in five days.

**Decided:** the check removes that footer itself, then looks at what's left. It still fails on attribution in a title, a
commit, or the middle of a sentence. A pre-push hook runs the same check, and each repo's quick tests, before CI does.

**Cost:** the check needs permission to edit pull requests, so it's no longer read-only. Pull requests from forks never get
that permission, so there it fails as before.

## One repo for the setup (December 2026)

**What happened:** my global rules were on my PC and nowhere else. My server had none, so the rule that keeps Claude out
of one of my old repos didn't exist there. My server guide was in a trading project, though my website runs on the same
account.

**Decided:** one repo that every device reads, written to be public, because the reasons are worth more to someone else
than the files are, and because it makes me keep secrets out of my setup in the first place.

**Cost:** whoever can push to `main` can change how Claude behaves on all my computers. So `main` takes pull requests
only, and the session-start pull is fast-forward only.

## Plugins for skills, an import for rules (December 2026)

**What happened:** the usual answer is a dotfiles repo with symlinks. On Windows those need Developer Mode or an
administrator, and a folder in my home directory never reaches a cloud session.

**Decided:** this repo is a Claude plugin marketplace, added once to my claude.ai account, which syncs skills and hooks to
every device and cloud session. A plugin can't carry global rules, so those are one import line in `~/.claude/CLAUDE.md`.

**Cost:** cloud sessions still don't get the global rules. Rules that matter there stay in each repo's own CLAUDE.md.

## Copy other people's skills, don't fork the repo (December 2026)

**What happened:** I wanted "forks of skills I like". A GitHub fork brings a whole repo for one folder, and an auto-updating
plugin can change what Claude does on my machine without my seeing it.

**Decided:** copy only the skill's folder, record its source, commit and license in `UPSTREAMS.tsv`, and merge updates as a
diff I read.

**Cost:** updates wait until I run `scripts/fork.sh check`.

## One copy of a guard, not one per repo (December 2026)

**What happened:** I put the same attribution check in six repos. By late December there were four versions of the file
and two different sets of patterns.

**Decided:** the master copy is in [`new-repo`](plugins/chase/skills/new-repo), and a hook in this plugin applies it to every
commit and PR command in any repo.

**Cost:** each repo still needs its own copy for its git hook and CI, so changing the pattern means updating them.

## No AI attribution (October 2026)

**What happened:** I turned co-author lines off in Claude Code's settings on one computer. My server didn't have that
setting, so its commits carried them, and I had to rewrite `main` to take them out.

**Decided:** a setting on one machine is a preference, not a rule. So it's in four places: the setting, a hook in Claude
Code, a git hook, and a CI check on the PR's text and commits.

**Cost:** more machinery than the problem looks like it needs. Each layer catches what the one before it can't see.

## Someone else's rules as my base (October 2026)

**Changed in December 2026:** Ponytail is the base now, as above. The rest of this entry is how it started.

**What happened:** I had no global CLAUDE.md, so each project started from nothing.

**Decided:** use the [Karpathy-inspired guidelines](https://github.com/multica-ai/andrej-karpathy-skills) unchanged: think
before coding, keep it simple, make surgical changes, work toward a checkable goal. My own rules are in a separate file, so
the original can be updated without losing them.

**Cost:** they favor caution over speed, which is slower on small tasks.

## Pay As You Go, to make free safer (October 2026)

**What happened:** Oracle's free-only accounts have trouble getting an Ampere server, and can lose an idle one.

**Decided:** upgrade to Pay As You Go, where the free servers stay free, then add a quota policy that sets everything
billable to zero. A budget alert only emails you. The quota is what stops the spending. The full policy is in
[the server guide](docs/oracle-cloud.md#1-oracle-account-and-a-0-guarantee).

**Cost:** a card on file, and a quota line to change the day I want something paid.
