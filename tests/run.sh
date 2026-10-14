#!/bin/sh
# Tests for the scripts, run against throwaway git repos.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fail=0

expect() { # expect STATUS DESCRIPTION COMMAND...
  want=$1
  desc=$2
  shift 2
  set +e
  "$@" >/dev/null 2>&1
  got=$?
  set -e
  if [ "$got" -eq "$want" ]; then
    echo "ok   $desc"
  else
    echo "FAIL $desc (exit $got, wanted $want)"
    fail=1
  fi
}

# check-scope.sh
repo=$tmp/repo
git init -q "$repo"
cd "$repo"
git config user.email t@example.com
git config user.name t
git config commit.gpgsign false
mkdir docs src
echo a >docs/a.md
git add . && git commit -qm base
git branch -q base
echo b >docs/b.md
git add . && git commit -qm in-scope
expect 0 "scope: change inside allowed prefix passes" \
  sh "$root/scripts/check-scope.sh" base docs/
echo c >src/c.txt
git add . && git commit -qm out-of-scope
expect 1 "scope: change outside allowed prefix fails" \
  sh "$root/scripts/check-scope.sh" base docs/
expect 0 "scope: both prefixes allowed passes" \
  sh "$root/scripts/check-scope.sh" base docs/ src/
expect 2 "scope: missing args is a usage error" \
  sh "$root/scripts/check-scope.sh" base
cd "$root"

# ratchet.sh
echo 5 >"$tmp/baseline"
expect 0 "ratchet: equal passes" sh scripts/ratchet.sh "$tmp/baseline" 5
expect 0 "ratchet: lower passes" sh scripts/ratchet.sh "$tmp/baseline" 3
expect 1 "ratchet: higher fails" sh scripts/ratchet.sh "$tmp/baseline" 6

# check-brief.sh
printf '## Goal\n' >"$tmp/bad.md"
expect 1 "brief: incomplete brief fails" sh scripts/check-brief.sh "$tmp/bad.md"
expect 0 "brief: shipped template passes" sh scripts/check-brief.sh briefs/bugfix-brief.md

exit "$fail"
