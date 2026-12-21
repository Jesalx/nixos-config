#!/usr/bin/env bash
# Fetch the latest Claude Code release manifest, which the nixpkgs claude-code
# derivation reads for its version and per-platform checksums.
set -euo pipefail

base=https://downloads.claude.ai/claude-code-releases
file="$(dirname "$(readlink -f "$0")")/manifest.zst.json"

latest=$(curl -fsSL "$base/latest")
current=$(jq -r .version "$file" 2>/dev/null || echo none)

if [ "$latest" = "$current" ]; then
  echo "claude-code already at $latest"
  exit 0
fi

curl -fsSL "$base/$latest/manifest.zst.json" -o "$file"
echo "claude-code $current -> $latest"
