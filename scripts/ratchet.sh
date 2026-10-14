#!/bin/sh
# A ratchet: a number that may only move in one direction.
# Usage: ratchet.sh BASELINE_FILE CURRENT_VALUE
# Fails if CURRENT_VALUE is above the number stored in BASELINE_FILE. When it
# is below, prints a reminder to lower the baseline so the gain is locked in.
# Manual section: Pipelines and gates.
set -eu

if [ "$#" -ne 2 ]; then
  echo "usage: $0 BASELINE_FILE CURRENT_VALUE" >&2
  exit 2
fi

baseline=$(cat "$1")
current=$2

if [ "$current" -gt "$baseline" ]; then
  echo "ratchet failed: $current > baseline $baseline" >&2
  exit 1
fi
if [ "$current" -lt "$baseline" ]; then
  echo "improved: $current < baseline $baseline; lower $1 to $current"
fi
exit 0
