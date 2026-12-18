#!/bin/sh
# Checks the gateway side of a Keycloak and FreeIPA setup, offline.
# Usage: sh run.sh    (needs ubixgate v0.3.0-beta.1 or later on PATH)
set -u
cd "$(dirname "$0")" || exit 1

command -v ubixgate >/dev/null 2>&1 || { echo "ubixgate is required" >&2; exit 1; }

echo "== the config is valid"
ubixgate check ubixgate.yaml

echo "== jdoe, in the FreeIPA group mcp-support, may use the ticket tools"
ubixgate policy explain -config ubixgate.yaml -user jdoe -groups ipausers,mcp-support \
  -client claude-code -tool tickets__ticket_list

echo "== asmith, in mcp-reports, may use the reports tools, whose token comes by exchange"
ubixgate policy explain -config ubixgate.yaml -user asmith -groups ipausers,mcp-reports \
  -client claude-code -tool reports__report_run

echo "== an administrator without an mcp- group is refused"
ubixgate policy explain -config ubixgate.yaml -user root-admin -groups admins,ipausers \
  -client claude-code -tool tickets__ticket_list
