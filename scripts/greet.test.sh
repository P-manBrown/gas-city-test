#!/bin/sh
# Tests for greet.sh. Run with: sh scripts/greet.test.sh
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
failures=0

# check NAME EXPECTED [ARG...]: run greet.sh with ARGs via sh and compare
# its output and exit status with EXPECTED and 0.
check() {
  case_name=$1
  expected=$2
  shift 2
  if actual=$(sh "$script_dir/greet.sh" "$@"); then
    status=0
  else
    status=$?
  fi
  if [ "$status" -eq 0 ] && [ "$actual" = "$expected" ]; then
    printf 'ok - %s\n' "$case_name"
  else
    printf 'not ok - %s\n' "$case_name"
    printf '  expected: %s (exit 0)\n' "$expected" >&2
    printf '  actual:   %s (exit %s)\n' "$actual" "$status" >&2
    failures=$((failures + 1))
  fi
}

check 'no argument prints the default greeting' 'Hello, world!'
check 'a name is greeted' 'Hello, Alice!' Alice
check 'a name with a space is kept as one value' 'Hello, Mary Ann!' 'Mary Ann'
check 'an empty name falls back to world' 'Hello, world!' ''

if [ "$failures" -gt 0 ]; then
  printf '%s test(s) failed\n' "$failures" >&2
  exit 1
fi
