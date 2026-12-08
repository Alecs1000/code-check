#!/usr/bin/env bash
# Pulls the upstream files /code-check uses into skills/code-check/vendor/
# and records each upstream commit in vendor/SOURCES.txt.
set -euo pipefail

cd "$(dirname "$0")/.."
DEST="skills/code-check/vendor"

# repo | ref | upstream path | vendored path
FILES="
DietrichGebert/ponytail|main|AGENTS.md|ponytail/AGENTS.md
DietrichGebert/ponytail|main|LICENSE|ponytail/LICENSE
DietrichGebert/ponytail|main|skills/ponytail-review/SKILL.md|ponytail/skills/ponytail-review/SKILL.md
DietrichGebert/ponytail|main|skills/ponytail-audit/SKILL.md|ponytail/skills/ponytail-audit/SKILL.md
cursor/plugins|main|cursor-team-kit/LICENSE|thermo/LICENSE
cursor/plugins|main|cursor-team-kit/skills/thermo-nuclear-code-quality-review/SKILL.md|thermo/SKILL.md
cursor/plugins|main|pstack/LICENSE|pstack/LICENSE
cursor/plugins|main|pstack/skills/interrogate/SKILL.md|pstack/skills/interrogate/SKILL.md
cursor/plugins|main|pstack/skills/blast-radius/SKILL.md|pstack/skills/blast-radius/SKILL.md
cursor/plugins|main|pstack/skills/no-comments/SKILL.md|pstack/skills/no-comments/SKILL.md
cursor/plugins|main|pstack/agents/comment-sicko.md|pstack/agents/comment-sicko.md
"

# "repo sha" lines; also the lookup table (works on bash 3, no assoc arrays).
sources=""
while IFS='|' read -r repo ref src dst; do
  [ -z "$repo" ] && continue
  sha=$(printf '%s' "$sources" | awk -v r="$repo" '$1==r {print $2}')
  if [ -z "$sha" ]; then
    sha=$(curl -fsSL -H "Accept: application/vnd.github.sha" "https://api.github.com/repos/$repo/commits/$ref")
    sources="$sources$repo $sha
"
  fi
  mkdir -p "$DEST/$(dirname "$dst")"
  # Pinned to the commit SHA so every file comes from the same snapshot.
  curl -fsSL "https://raw.githubusercontent.com/$repo/$sha/$src" -o "$DEST/$dst"
done <<< "$FILES"

printf '%s' "$sources" > "$DEST/SOURCES.txt"
echo "Synced:"; cat "$DEST/SOURCES.txt"
