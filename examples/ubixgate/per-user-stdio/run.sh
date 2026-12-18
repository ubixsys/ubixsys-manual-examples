#!/bin/sh
# Checks a per-user stdio upstream config, offline (uBixGate v0.2.0-beta.1).
# Usage: sh run.sh    (needs ubixgate v0.2.0-beta.1 or later on PATH)
set -u
cd "$(dirname "$0")" || exit 1

command -v ubixgate >/dev/null 2>&1 || { echo "ubixgate is required" >&2; exit 1; }

echo "== the config is valid"
ubixgate check ubixgate.yaml

echo "== without catalog_path the gateway refuses it"
sed '/catalog_path/d' ubixgate.yaml > no-catalog.yaml
ubixgate check no-catalog.yaml
rm -f no-catalog.yaml

echo "== bob (staff) may call it"
ubixgate policy explain -config ubixgate.yaml -user bob -groups staff -tool tracker__issue_list
