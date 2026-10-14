#!/bin/sh
# Initialise and unseal a fresh uBixVault, then write and read a KV v2 secret.
# Usage: UBIXVAULT_ADDR=http://127.0.0.1:8200 sh run.sh
set -eu

addr="${UBIXVAULT_ADDR:-http://127.0.0.1:8200}"

command -v curl >/dev/null 2>&1 || { echo "curl is required" >&2; exit 1; }
command -v jq >/dev/null 2>&1 || { echo "jq is required" >&2; exit 1; }

echo "== initialize (3 shares, threshold 2)"
init=$(curl -fsS -X POST "$addr/v1/sys/init" -d '{"secret_shares":3,"secret_threshold":2}')
key0=$(printf '%s' "$init" | jq -r '.keys[0]')
key1=$(printf '%s' "$init" | jq -r '.keys[1]')
token=$(printf '%s' "$init" | jq -r '.root_token')

echo "== unseal with two shares"
curl -fsS -X POST "$addr/v1/sys/unseal" -d "{\"key\":\"$key0\"}" >/dev/null
curl -fsS -X POST "$addr/v1/sys/unseal" -d "{\"key\":\"$key1\"}"
echo

echo "== write secret/data/app"
curl -fsS -H "X-Vault-Token: $token" -X POST "$addr/v1/secret/data/app" \
  -d '{"data":{"api_key":"sk-123"}}'
echo

echo "== read secret/data/app"
curl -fsS -H "X-Vault-Token: $token" "$addr/v1/secret/data/app"
echo

# Example only: a real deployment stores the shares and root token safely.
echo "== root token (export it for the other examples)"
echo "export VAULT_TOKEN=$token"
