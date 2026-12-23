#!/usr/bin/env bash
# PostToolUse hook for Edit and Write: runs gofmt on the Go file Claude edited.
# Skips a file that was not gofmt-clean just before the edit, so an edit never
# pulls unrelated formatting, or the user's own unformatted work, into the diff.
# Also skips vendored and generated files, which must match their tool's output.
set -euo pipefail

input=$(cat)
file=$(jq -er .tool_input.file_path <<<"$input")
[[ -f $file && ! -L $file && $file != */vendor/* ]] || exit 0
! grep -qE '^// Code generated .* DO NOT EDIT\.$' "$file" || exit 0
command -v gofmt >/dev/null || {
  echo "gofmt not found, so $file was not formatted" >&2
  exit 1
}

# A created file has no earlier version, which counts as clean. One that is
# missing or does not parse does not.
unclean=$(jq -ej '.tool_response | if .type == "create" then "" else .originalFile end' <<<"$input" | gofmt -l 2>/dev/null) || exit 0
[[ -z $unclean ]] || exit 0

# Code can be broken partway through a change, so a syntax error is not a failure.
unformatted=$(gofmt -l "$file" 2>/dev/null) || exit 0
[[ -z $unformatted ]] || gofmt -w "$file"
