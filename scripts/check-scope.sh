#!/bin/sh
# Fail if the current branch changes files outside the allowed path prefixes.
# Usage: check-scope.sh BASE_REF PREFIX [PREFIX...]
# Example: check-scope.sh origin/main docs/ README.md
# Manual section: Lanes. A lane owns a set of paths; this enforces it.
set -eu

if [ "$#" -lt 2 ]; then
  echo "usage: $0 BASE_REF PREFIX [PREFIX...]" >&2
  exit 2
fi

base=$1
shift
bad=0

for file in $(git diff --name-only "$base"...HEAD); do
  ok=0
  for prefix in "$@"; do
    case $file in
      "$prefix"*) ok=1 ;;
    esac
  done
  if [ "$ok" -eq 0 ]; then
    echo "out of scope: $file" >&2
    bad=1
  fi
done

exit "$bad"
