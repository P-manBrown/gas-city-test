#!/bin/sh
# Tests for greet.sh. Run from any directory: sh scripts/greet.test.sh
set -eu

dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
failures=0

# check DESCRIPTION EXPECTED [ARG...]
# Run greet.sh with ARG... and compare its stdout with EXPECTED.
# A non-zero exit status from greet.sh also counts as a failure.
check() {
  description=$1
  expected=$2
  shift 2
  if actual=$(sh "$dir/greet.sh" "$@"); then
    status=0
  else
    status=$?
  fi
  if [ "$status" -eq 0 ] && [ "$actual" = "$expected" ]; then
    printf 'PASS: %s\n' "$description"
  else
    printf 'FAIL: %s\n' "$description"
    printf '  expected: %s (exit 0)\n' "$expected"
    printf '  actual:   %s (exit %s)\n' "$actual" "$status"
    failures=$((failures + 1))
  fi
}

check 'no argument' 'Hello, world!'
check 'with name' 'Hello, Alice!' Alice

if [ "$failures" -ne 0 ]; then
  exit 1
fi
