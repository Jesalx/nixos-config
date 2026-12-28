#!/usr/bin/env bash
# Bump packages/betterleaks/default.nix to the latest GitHub release, taking the
# tarball hash from the release's published sha256 digest.
set -euo pipefail

file="$(dirname "$(readlink -f "$0")")/default.nix"

release=$(curl -fsSL https://api.github.com/repos/betterleaks/betterleaks/releases/latest)
latest=$(jq -r '.tag_name | ltrimstr("v")' <<<"$release")
current=$(sed -nE 's/^  version = "(.*)";/\1/p' "$file")

if [ "$latest" = "$current" ]; then
  echo "betterleaks already at $latest"
  exit 0
fi

digest=$(jq -er --arg name "betterleaks_${latest}_linux_x64.tar.gz" \
  '.assets[] | select(.name == $name) | .digest' <<<"$release") ||
  { echo "no tarball digest in $latest" >&2; exit 1; }
hash=$(nix hash convert --hash-algo sha256 --from base16 --to sri "${digest#sha256:}")

sed -i -E \
  -e "s|^  version = \".*\";|  version = \"$latest\";|" \
  -e "s|hash = \".*\";|hash = \"$hash\";|" \
  "$file"

echo "betterleaks $current -> $latest"
