#!/bin/sh
# Fail if an agent brief is missing a required heading.
# Usage: check-brief.sh BRIEF.md [BRIEF.md...]
# Manual section: Briefs and decisions. A brief must say what "done" means.
set -eu

status=0
for file in "$@"; do
  for heading in "Goal" "Scope" "Done means" "Plan first" "Ask, don't guess"; do
    if ! grep -q "^## $heading\$" "$file"; then
      echo "$file: missing heading '## $heading'" >&2
      status=1
    fi
  done
done
exit "$status"
