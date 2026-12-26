#!/usr/bin/env bash
# Keep copies of other people's skills, with their source, license and updates. The record is UPSTREAMS.tsv.
#   scripts/fork.sh add owner/repo path/to/skill "why I use it"   copy a skill in and record it
#   scripts/fork.sh check                                         list copies whose source has changed since
#   scripts/fork.sh update plugins/forks/skills/NAME              merge the source's changes, keeping my edits
# Read the diff before you commit: a skill is instructions that run with your permissions.
set -euo pipefail
cd "$(dirname "$0")/.."
list=UPSTREAMS.tsv
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT

fetch() { # owner/repo [commit] -> bare-ish clone in $tmp/src with FETCH_HEAD at that commit (or the default branch)
  [ -d "$tmp/src" ] || git init -q "$tmp/src"
  git -C "$tmp/src" config core.autocrlf false # or on Windows every copied file looks edited to the next update
  git -C "$tmp/src" fetch -q --depth 1 "https://github.com/$1" "${2:-HEAD}"
  git -C "$tmp/src" rev-parse FETCH_HEAD
}
files() { git -C "$tmp/src" ls-tree -r --name-only "$1" -- "$2"; }

case "${1:-}" in
  add)
    repo=$2; path=${3%/}; why=$4; name=$(basename "$path"); dest="plugins/forks/skills/$name"
    [ ! -e "$dest" ] || { echo "$dest is already here; use update" >&2; exit 1; }
    sha=$(fetch "$repo")
    [ -n "$(files "$sha" "$path/SKILL.md")" ] || { echo "no SKILL.md at $path in $repo" >&2; exit 1; }
    mkdir -p "$dest"
    git -C "$tmp/src" archive "$sha" "$path" | tar -x -C "$tmp"
    cp -R "$tmp/$path/." "$dest/"
    lic=$(git -C "$tmp/src" ls-tree --name-only "$sha" | grep -iE '^(licen[sc]e|copying)' | head -1 || true)
    if [ -n "$lic" ]; then
      git -C "$tmp/src" show "$sha:$lic" > "$dest/LICENSE"; terms=$(sed -n '/[^[:space:]]/{s/^[[:space:]]*//;p;q;}' "$dest/LICENSE")
    else
      terms="none found"; echo "warning: $repo has no license file, so check you may publish a copy" >&2
    fi
    printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$dest" "$repo" "$path" "$sha" "$terms" "$why" >> "$list"
    echo "added $dest from $repo at ${sha:0:12} ($terms)" ;;
  check)
    changed=0
    while IFS=$'\t' read -r dest repo path sha _; do
      [ "$dest" != local ] || continue
      if grep -rlE '^(<<<<<<< mine|>>>>>>> source)' "$dest"; then changed=1; echo "conflict $dest: resolve the files above"; fi
      rm -rf "$tmp/src"; new=$(fetch "$repo"); fetch "$repo" "$sha" >/dev/null
      if git -C "$tmp/src" diff --quiet "$sha" "$new" -- "$path"; then echo "current  $dest"
      else changed=1; echo "changed  $dest"; git -C "$tmp/src" diff --stat "$sha" "$new" -- "$path"; fi
    done < "$list"
    exit $changed ;;
  update)
    want=${2%/}
    row=$(awk -F'\t' -v d="$want" '$1 == d' "$list"); [ -n "$row" ] || { echo "$want isn't in $list" >&2; exit 1; }
    IFS=$'\t' read -r dest repo path sha _ <<< "$row"
    new=$(fetch "$repo"); fetch "$repo" "$sha" >/dev/null
    conflicts=0
    while IFS= read -r f; do
      mine="$dest"; [ "$f" = "$path" ] || mine="$dest/${f#"$path"/}"
      git -C "$tmp/src" show "$sha:$f" > "$tmp/old" 2>/dev/null || : > "$tmp/old"
      git -C "$tmp/src" show "$new:$f" > "$tmp/new" 2>/dev/null || rm -f "$tmp/new"
      if [ ! -e "$tmp/new" ]; then
        if [ -e "$mine" ] && cmp -s "$mine" "$tmp/old"; then rm "$mine"; echo "removed  $mine"
        elif [ -e "$mine" ]; then echo "kept     $mine: gone from the source, but it has my edits"; fi
      elif [ ! -e "$mine" ] || cmp -s "$mine" "$tmp/old"; then
        mkdir -p "$(dirname "$mine")"; cat "$tmp/new" > "$mine"
      else
        git merge-file -q -L mine -L before -L source "$mine" "$tmp/old" "$tmp/new" || { conflicts=1; echo "conflict $mine"; }
      fi
    done < <({ files "$sha" "$path"; files "$new" "$path"; } | sort -u)
    # Recorded even with conflicts: the files now hold the new version, so merging from the old one again would repeat them.
    awk -F'\t' -v OFS='\t' -v d="$dest" -v n="$new" '$1 == d { $4 = n } 1' "$list" > "$tmp/list" && cat "$tmp/list" > "$list"
    [ $conflicts = 0 ] || echo "resolve the conflicts above before you commit; check lists any that are left"
    echo "updated $dest to ${new:0:12}; read git diff before you commit"
    exit $conflicts ;;
  *) sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac
