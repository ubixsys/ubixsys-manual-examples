#!/bin/sh
# Create a read-only policy and a token for it; show 200 on read, 403 on write.
# Usage: VAULT_TOKEN=<root token> sh run.sh
set -eu

addr="${UBIXVAULT_ADDR:-http://127.0.0.1:8200}"
: "${VAULT_TOKEN:?set VAULT_TOKEN to a root token of an unsealed vault}"

command -v curl >/dev/null 2>&1 || { echo "curl is required" >&2; exit 1; }
command -v jq >/dev/null 2>&1 || { echo "jq is required" >&2; exit 1; }

root="X-Vault-Token: $VAULT_TOKEN"

echo "== seed secret/data/app"
curl -fsS -H "$root" -X POST "$addr/v1/secret/data/app" -d '{"data":{"api_key":"sk-123"}}' >/dev/null

echo "== write policy app-ro"
curl -fsS -H "$root" -X PUT "$addr/v1/sys/policies/acl/app-ro" \
  -d '{"path":{"secret/data/app":{"capabilities":["read"]}}}'

echo "== create a token with policy app-ro"
ro=$(curl -fsS -H "$root" -X POST "$addr/v1/auth/token/create" -d '{"policies":["app-ro"]}' |
  jq -r '.auth.client_token')

echo "== read with the scoped token (expect 200)"
curl -sS -o /dev/null -w '%{http_code}\n' -H "X-Vault-Token: $ro" "$addr/v1/secret/data/app"

echo "== write with the scoped token (expect 403)"
curl -sS -o /dev/null -w '%{http_code}\n' -H "X-Vault-Token: $ro" -X POST "$addr/v1/secret/data/app" \
  -d '{"data":{"api_key":"nope"}}'
