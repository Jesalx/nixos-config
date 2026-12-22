#!/usr/bin/env bash
# Write the latest Antigravity CLI version, URL and hash to sources.json, in the
# format the nixpkgs antigravity-cli derivation reads.
set -euo pipefail

base=https://storage.googleapis.com/antigravity-public/antigravity-cli
file="$(dirname "$(readlink -f "$0")")/sources.json"

latest=$(curl -fsSL "$base/latest")
current=$(jq -r .version "$file" 2>/dev/null || echo none)

if [ "$latest" = "$current" ]; then
  echo "antigravity-cli already at $latest"
  exit 0
fi

entry=$(curl -fsSL "$base/$latest/manifest.json" | jq -e '.platforms["linux-x64"]')
url=$(jq -er .url <<<"$entry")
hash=$(nix hash convert --hash-algo sha512 --to sri "$(jq -er .sha512 <<<"$entry")")

sources=$(jq -n --arg version "$latest" --arg url "$url" --arg hash "$hash" \
  '{version: $version, platforms: {"x86_64-linux": {glibc: {url: $url, hash: $hash}}}}')
echo "$sources" >"$file"
echo "antigravity-cli $current -> $latest"
