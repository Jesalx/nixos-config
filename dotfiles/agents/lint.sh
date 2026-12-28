#!/usr/bin/env bash
# Checks the shared agent files for mistakes that agents do not report, such as a
# rule without a `trigger:`, which Antigravity silently drops.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

status=0
fail() {
  echo "dotfiles/$1: $2" >&2
  status=1
}

body() { sed '1,/^---$/d' "$1"; }
# Prints a frontmatter key's value, including the list items below it.
field() {
  awk -v key="$2:" '
    NR == 1 && !/^---$/ || NR > 1 && /^---$/ { exit }
    /^[^ ]/ { found = ($1 == key) }
    found { sub("^" key " *", ""); print }' "$1"
}

# Only tracked files, because machine-local skills are gitignored.
for rule in $(git ls-files 'agents/rules/*.md'); do
  # Quotes stay in the comparison: YAML reads an unquoted leading `*` as an alias.
  paths=$(field "$rule" paths | sed 's/^ *- *//; /^$/d' | sort)
  globs=$(field "$rule" globs | awk '{ gsub(/, */, "\"\n\""); print }' | sort)
  case $(field "$rule" trigger) in
    always_on) [[ -z $paths$globs ]] || fail "$rule" "always_on rule has paths: or globs:" ;;
    glob) [[ $paths == \"* && $paths == "$globs" ]] || fail "$rule" "paths: and globs: differ, are empty or lack double quotes" ;;
    *) fail "$rule" "trigger: must be always_on or glob" ;;
  esac
done

lean=$(field antigravity/agents/lean.md description)
for skill in $(git ls-files 'agents/skills/*/SKILL.md'); do
  name=$(basename "$(dirname "$skill")")
  [[ $(field "$skill" name) == "$name" ]] || fail "$skill" "name: does not match the directory"
  if [[ $(field "$skill" context) == fork && $lean != *"\`$name\`"* ]]; then
    fail "$skill" "forked skill is not named in antigravity/agents/lean.md"
  fi
done

[[ $(body claude/agents/lean.md) == "$(body antigravity/agents/lean.md)" ]] ||
  fail claude/agents/lean.md "body differs from antigravity/agents/lean.md"

exit "$status"
