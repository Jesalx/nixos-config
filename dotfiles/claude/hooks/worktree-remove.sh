#!/usr/bin/env bash
# WorktreeRemove hook: removes the jj workspace and its directory.
# Reads {"worktree_path"} from stdin. There is no git fallback, so the
# directory must be gone on success.
set -euo pipefail

path=$(jq -er .worktree_path)

# jj refuses to remove a stale workspace from inside it.
jj --repository "$path" workspace update-stale >&2
# Without stringify, jj quotes names such as "a b", and remove finds no match.
name=$(jj --repository "$path" workspace list -T 'if(current_workspace, stringify(name))')
# Refuses if a file is too large to snapshot, so that it is not lost.
jj --repository "$path" workspace remove "$name" >&2
# jj only warns when it cannot delete the directory.
rm -rf -- "$path"
