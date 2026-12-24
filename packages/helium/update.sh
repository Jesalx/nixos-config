#!/usr/bin/env bash
# Bump packages/helium/default.nix to the latest GitHub release, taking the
# tarball hashes from the release's published sha256 digests.
set -euo pipefail

repo=imputnet/helium-linux
file="$(dirname "$(readlink -f "$0")")/default.nix"

api() { curl -fsSL "https://api.github.com/repos/$repo/$1"; }

release=$(api releases/latest)
latest=$(jq -r .tag_name <<<"$release")
current=$(sed -nE 's/^  version = "(.*)";/\1/p' "$file")

if [ "$latest" = "$current" ]; then
  echo "helium already at $latest"
  exit 0
fi

# Prints the SRI hash of the release's Linux tarball for a given arch.
sri_hash() {
  local digest
  digest=$(jq -r ".assets[] | select(.name == \"helium-$latest-$1_linux.tar.xz\") | .digest" <<<"$release")
  [ -n "$digest" ] || { echo "no tarball digest for $1 in $latest" >&2; exit 1; }
  nix hash convert --hash-algo sha256 --from base16 --to sri "${digest#sha256:}"
}

x86=$(sri_hash x86_64)
arm=$(sri_hash arm64)

sed -i -E \
  -e "s|^  version = \".*\";|  version = \"$latest\";|" \
  -e "/\"x86_64-linux\" = \{/,/\};/ s|hash = \".*\";|hash = \"$x86\";|" \
  -e "/\"aarch64-linux\" = \{/,/\};/ s|hash = \".*\";|hash = \"$arm\";|" \
  "$file"

echo "helium $current -> $latest"
