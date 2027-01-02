#!/usr/bin/env bash
# WorktreeCreate hook: replaces Claude Code's git worktree with a jj workspace.
# Reads {"name", "cwd"} from stdin; prints the new workspace path as the last
# stdout line (all other output goes to stderr).
set -euo pipefail

input=$(cat)
name=$(jq -er .name <<<"$input")
cwd=$(jq -er .cwd <<<"$input")

root=$(cd "$cwd" && jj workspace root)
# jj searches upward, so it would pick the outer repo for a nested git repo.
git_root=$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null) || git_root=$root
if [[ $git_root == "$root"/* ]]; then
  echo "$git_root is a git repo without jj, inside the jj repo $root" >&2
  exit 1
fi
# Must live outside the repo, or Claude Code rejects it. dotfiles/zsh/.zshrc
# keeps this path out of zoxide, so change both.
dir="$HOME/.claude/worktrees/$(basename "$root")/$name"

mkdir -p "$(dirname "$dir")"
jj --repository "$root" workspace add "$dir" >&2

# direnv approves by path, so carry over an approval of the same .envrc.
if cmp -s "$root/.envrc" "$dir/.envrc" &&
  (cd "$root" && direnv status --json) | jq -e '.state.foundRC.allowed == 0' >/dev/null; then
  direnv allow "$dir" >&2
fi
echo "$dir"
