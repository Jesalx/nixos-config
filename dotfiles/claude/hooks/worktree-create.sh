#!/usr/bin/env bash
# WorktreeCreate hook: replaces Claude Code's git worktree with a jj workspace.
# Reads {"name", "cwd"} from stdin; prints the new workspace path as the last
# stdout line (all other output goes to stderr).
set -euo pipefail

input=$(cat)
name=$(jq -er .name <<<"$input")
cwd=$(jq -er .cwd <<<"$input")

root=$(jj --repository "$cwd" workspace root)
# Must live outside the repo, or Claude Code rejects it.
dir="$HOME/.claude/worktrees/$(basename "$root")/$name"

mkdir -p "$(dirname "$dir")"
jj --repository "$root" workspace add "$dir" >&2
echo "$dir"
