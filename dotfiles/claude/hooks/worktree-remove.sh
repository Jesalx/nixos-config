#!/usr/bin/env bash
# WorktreeRemove hook: forgets the jj workspace and deletes its directory.
# Reads {"worktree_path"} from stdin. There is no git fallback, so the
# directory must be gone on success.
set -euo pipefail

path=$(jq -er .worktree_path)

jj --repository "$path" workspace forget >&2
rm -rf -- "$path"
