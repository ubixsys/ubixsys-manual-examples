#!/bin/sh
# Shows what a shadow rule reports, offline (uBixGate v0.2.0-beta.1).
# Usage: sh run.sh    (needs ubixgate v0.2.0-beta.1 or later on PATH)
set -u
cd "$(dirname "$0")" || exit 1

command -v ubixgate >/dev/null 2>&1 || { echo "ubixgate is required" >&2; exit 1; }

echo "== the config is valid"
ubixgate check ubixgate.yaml

echo "== alice deletes a ticket: allowed, and the shadow rule reports it"
ubixgate policy explain -config ubixgate.yaml -user alice -groups developers \
  -tool tickets__ticket_delete

echo "== alice reads a ticket: allowed, no shadow match"
ubixgate policy explain -config ubixgate.yaml -user alice -groups developers \
  -tool tickets__ticket_get
