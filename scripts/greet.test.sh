#!/bin/sh
# Tests for greet.sh. Run from any directory: sh scripts/greet.test.sh

# Resolve this file's directory so the test works from any working directory.
dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
failures=0

# check <name> <expected> <actual>: print one result line and count failures.
check() {
  if [ "$2" = "$3" ]; then
    printf 'ok   %s\n' "$1"
  else
    printf 'FAIL %s\n  expected: %s\n  actual:   %s\n' "$1" "$2" "$3"
    failures=$((failures + 1))
  fi
}

check 'no argument' 'Hello, world!' "$(sh "$dir/greet.sh")"
check 'one argument' 'Hello, Alice!' "$(sh "$dir/greet.sh" Alice)"

printf '%d failure(s)\n' "$failures"
if [ "$failures" -ne 0 ]; then
  exit 1
fi
