# Why each rule exists

Newest first. Each entry is what happened, what I decided and what it costs me. If an entry stops being true, I change
the rule and say so here instead of deleting the entry.

## One repo for the setup (December 2026)

**What happened:** my global rules were on my PC and nowhere else. My server had none, so the rule that keeps Claude out
of one of my old repos didn't exist there. My server guide was in a trading project, though my website runs on the same
account.

**Decided:** one public repo that every device reads. Public, because the reasons are worth more to someone else than the
files are, and because it makes me keep secrets out of my setup in the first place.

**Cost:** whoever can push to `main` can change how Claude behaves on all my computers. So `main` takes pull requests
only, and the session-start pull is fast-forward only.

## Plugins for skills, an import for rules (December 2026)

**What happened:** the usual answer is a dotfiles repo with symlinks. On Windows those need Developer Mode or an
administrator, and a folder in my home directory never reaches a cloud session, where a lot of my work happens.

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
