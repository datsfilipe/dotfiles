#!/usr/bin/env bash
set -euo pipefail
source "$(git rev-parse --show-toplevel)/scripts/lib/update-source.sh"
SCRIPT_DIR=$(script_dir)
VERSION=$(github_latest_tag datsfilipe/trxsh)
release_hash() {
  local url="https://github.com/datsfilipe/trxsh/releases/download/${VERSION}/trxsh-${VERSION}-$1.tar.gz"
  local hash
  hash=$(nix-prefetch-url "$url") || return
  nix hash convert --hash-algo sha256 --to base64 "$hash"
}

NEW_HASH=$(release_hash linux-amd64)
DARWIN_HASH=$(release_hash darwin-arm64)
cat >"$SCRIPT_DIR/source.json" <<EOF
{
  "sha256": "${NEW_HASH}",
  "version": "${VERSION}",
  "sha256-darwin-arm64": "${DARWIN_HASH}"
}
EOF
echo "Updated source.json with new hash: ${NEW_HASH} for version: ${VERSION}"
