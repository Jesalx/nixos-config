#!/usr/bin/env bash
# Commits only the changes in a patch, leaving the rest in the working copy.
# Usage: split-patch.sh <message> < patch
# The patch is a subset of `jj diff --git`. If it does not apply, jj aborts the
# split and the repo is unchanged.
set -euo pipefail

message=$1
SPLIT_PATCH=$(</dev/stdin)
export SPLIT_PATCH

# jj commits whatever the diff editor leaves in $right, so reset it to the
# parent's files and apply the patch there.
edit='set -e
rm -rf "$2"
cp -R "$1" "$2"
chmod -R u+w "$2"
git -C "$2" apply --recount - <<<"$SPLIT_PATCH"'

jj split -m "$message" --tool split-patch \
  --config ui.diff-instructions=false \
  --config 'merge-tools.split-patch.program="bash"' \
  --config "merge-tools.split-patch.edit-args=['-c', '''$edit''', '_', '\$left', '\$right']"
