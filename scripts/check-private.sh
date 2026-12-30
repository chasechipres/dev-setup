#!/usr/bin/env bash
# Refuse to publish anything that points at my devices or accounts. Run by the pre-commit hook and CI.
# gitleaks finds keys and tokens; this finds what isn't secret-shaped: addresses, tailnet names, account ids, emails.
set -euo pipefail
cd "$(dirname "$0")/.."
git ls-files --error-unmatch README.md > /dev/null # stop here if git can't list the files, instead of passing
bad=0
names=$(git ls-files | grep -E '(^|/)(\.credentials\.json|\.claude\.json|history\.jsonl|settings\.local\.json|\.env)$|\.(key|pem)$' || true)
if [ -n "$names" ]; then echo "never commit: $names"; bad=1; fi
# security-audit's own tests hold made-up addresses and logins, and the copy stays unedited, so they're skipped.
hits=$(git ls-files -z | grep -zvE '^scripts/check-private\.sh$|^plugins/forks/skills/security-audit/.*\.test\.cjs$' | xargs -0 grep -nIE \
  -e '\b([0-9]{1,3}\.){3}[0-9]{1,3}\b' \
  -e '[a-z0-9-]+\.ts\.net' \
  -e 'ocid1\.[a-z]+' \
  -e '[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.[A-Za-z]{2,}' \
  -e 'BEGIN [A-Z ]*PRIVATE KEY' || true)
# Allowed: localhost, "any address", Cloudflare's public DNS, example.com and example.invalid, git@github.com, noreply addresses, and the one in
# Jane Street's license, which has to stay as they wrote it.
hits=$(printf '%s\n' "$hits" | sed -E 's/127\.0\.0\.1|0\.0\.0\.0|1\.1\.1\.1|[A-Za-z0-9._%+-]+@example\.(com|invalid)|git@github\.com|opensource-contacts@janestreet\.com|noreply@[a-z.]+//g' \
  | grep -E '([0-9]{1,3}\.){3}[0-9]{1,3}|[a-z0-9-]+\.ts\.net|ocid1\.|[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.[A-Za-z]{2,}|PRIVATE KEY' || true)
if [ -n "$hits" ]; then echo "private details (use a placeholder like <public IP>):"; echo "$hits"; bad=1; fi
exit $bad
