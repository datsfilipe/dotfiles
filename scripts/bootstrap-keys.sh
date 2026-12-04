#!/usr/bin/env bash
set -euo pipefail
umask 077

SSH_KEY="$HOME/.ssh/alt_key"
KEY_FILE="/var/lib/sops-nix/key.txt"
SOPS_CONFIG=".sops.yaml"

for bin in ssh-to-age age-keygen sudo; do
  if ! command -v "$bin" >/dev/null 2>&1; then
    printf 'error: %s is not installed\n' "$bin" >&2
    exit 1
  fi
done

if [ ! -f "$SOPS_CONFIG" ]; then
  printf 'error: run this script from the repository root\n' >&2
  exit 1
fi

recipient_is_known() {
  grep -qF "$1" "$SOPS_CONFIG"
}

invalid_key_file=false
if sudo test -f "$KEY_FILE"; then
  if existing=$(sudo age-keygen -y "$KEY_FILE" 2>/dev/null); then
    if recipient_is_known "$existing"; then
      printf 'key already installed: %s\n' "$KEY_FILE"
      exit 0
    fi
    printf 'error: the key in %s is not listed in %s\n' "$KEY_FILE" "$SOPS_CONFIG" >&2
    exit 1
  fi
  invalid_key_file=true
  printf 'invalid age key in %s; checking %s\n' "$KEY_FILE" "$SSH_KEY"
fi

if [ ! -f "$SSH_KEY" ]; then
  printf 'error: SSH key not found: %s\n' "$SSH_KEY" >&2
  exit 1
fi

TMP=$(mktemp)
cleanup() {
  rm -f "$TMP"
}
trap cleanup EXIT

ssh-to-age -private-key -i "$SSH_KEY" >"$TMP"
derived=$(age-keygen -y "$TMP")

if ! recipient_is_known "$derived"; then
  printf 'error: the key derived from %s is not listed in %s\n' "$SSH_KEY" "$SOPS_CONFIG" >&2
  exit 1
fi

if [ "$invalid_key_file" = true ]; then
  backup="${KEY_FILE}.invalid.$(date +%Y%m%d%H%M%S)"
  sudo install -m 600 -o root -g root "$KEY_FILE" "$backup"
  printf 'saved invalid key: %s\n' "$backup"
fi

sudo install -D -m 600 -o root -g root "$TMP" "$KEY_FILE"
printf 'installed key: %s\n' "$KEY_FILE"
printf 'run just switch <host> to install secrets\n'
