#!/usr/bin/env bash
# Remove disable-model-invocation from each skill listed in invocable-skills.txt,
# so the agent can use it without being named. Run again after every upstream
# sync: a skill upstream changed gets its flag removed again; others are untouched.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
skills="$here/../harness/pstack/claude-code/skills"
while IFS= read -r name; do
  [ -n "$name" ] || continue
  file="$skills/$name/SKILL.md"
  [ -f "$file" ] || { echo "missing: $file" >&2; exit 1; }
  sed -i '' '/^disable-model-invocation: true$/d' "$file"
done < "$here/invocable-skills.txt"
