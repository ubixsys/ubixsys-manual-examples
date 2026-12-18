#!/bin/sh
# uBixCollie behind uBixGate, the parts that run offline.
# Usage: sh run.sh   (needs ubixgate v0.2.0-beta.1 and ubixcollie v0.1.0-beta.4 on PATH)
set -eu
cd "$(dirname "$0")" || exit 1

for tool in ubixgate ubixcollie jq; do
  command -v "$tool" >/dev/null 2>&1 || { echo "$tool is required" >&2; exit 1; }
done

echo "== the gateway config is valid"
ubixgate check gateway.yaml

echo "== a staff member in support may search the handbook"
ubixgate policy explain -config gateway.yaml -user carol -groups staff,support \
  -tool handbook__search_handbook

echo "== uBixCollie reads the collection and splits it into cited passages"
UBIXCOLLIE_COLLECTIONS=collections
UBIXCOLLIE_DATA=$(mktemp -d)
export UBIXCOLLIE_COLLECTIONS UBIXCOLLIE_DATA
trap 'rm -rf "$UBIXCOLLIE_DATA"' EXIT
ubixcollie fetch handbook >/dev/null
ubixcollie extract handbook >/dev/null
ubixcollie chunk handbook

echo "== who may see each document"
jq -r '.documents[] | "\(.id): \(if .access == [] then "every caller" else (.access | join(", ")) end)"' \
  "$UBIXCOLLIE_DATA/handbook/manifest.json"
