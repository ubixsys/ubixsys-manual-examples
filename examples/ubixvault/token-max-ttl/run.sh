#!/bin/sh
# Per-role token_max_ttl on a userpass user (uBixVault 1.5.0).
# Usage: VAULT_TOKEN=<root token> sh run.sh
set -eu

addr="${UBIXVAULT_ADDR:-http://127.0.0.1:8200}"
: "${VAULT_TOKEN:?set VAULT_TOKEN to a root token of an unsealed vault}"

command -v curl >/dev/null 2>&1 || { echo "curl is required" >&2; exit 1; }

root="X-Vault-Token: $VAULT_TOKEN"

echo "== create user alice: token_ttl 30m, token_max_ttl 1h (expect 204)"
curl -sS -o /dev/null -w '%{http_code}\n' -H "$root" -X POST "$addr/v1/auth/userpass/users/alice" \
  -d '{"password":"change-me","policies":[],"token_ttl":"30m","token_max_ttl":"1h"}'

echo "== read it back"
curl -fsS -H "$root" "$addr/v1/auth/userpass/users/alice"
echo

echo "== token_ttl larger than token_max_ttl is refused (expect 400)"
curl -sS -o /dev/null -w '%{http_code}\n' -H "$root" -X POST "$addr/v1/auth/userpass/users/bob" \
  -d '{"password":"change-me","policies":[],"token_ttl":"2h","token_max_ttl":"1h"}'
