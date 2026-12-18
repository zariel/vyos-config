#!/bin/bash
# ddclient reads its RFC 2136 key from /config/auth, including after a reboot.
set -euo pipefail
umask 077
key=/config/auth/vpn-ddns.key
tmp=$(mktemp "$key.XXXXXX")
trap 'rm -f "$tmp"' EXIT
SOPS_AGE_KEY_FILE=/config/secrets/age.key sops --decrypt --extract '["tsig_key"]' \
  /config/config-parts/vpn-ddns.sops.yaml > "$tmp"
test -s "$tmp"
if ! cmp -s "$tmp" "$key"; then
  mv -f "$tmp" "$key"
fi
