#!/bin/sh
# Tests for greet.sh. Exits 0 when every case passes, 1 otherwise.

# Resolve greet.sh relative to this file so the test works from any directory.
script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd) || exit 1
greet="$script_dir/greet.sh"

failures=0

# check <description> <expected output> [greet.sh arguments...]
check() {
  description=$1
  expected=$2
  shift 2
  actual=$(sh "$greet" "$@")
  status=$?
  if [ "$status" -ne 0 ]; then
    printf 'FAIL: %s: exit status %s (expected 0)\n' "$description" "$status" >&2
    failures=$((failures + 1))
  elif [ "$actual" != "$expected" ]; then
    printf 'FAIL: %s\n  expected: %s\n  actual:   %s\n' "$description" "$expected" "$actual" >&2
    failures=$((failures + 1))
  else
    printf 'ok: %s\n' "$description"
  fi
}

check 'greets the first argument' 'Hello, Alice!' Alice
check 'greets world without arguments' 'Hello, world!'
check 'ignores the second and later arguments' 'Hello, Alice!' Alice Bob
check 'keeps a name with a space as one argument' 'Hello, Mary Ann!' 'Mary Ann'
check 'prints the name literally' 'Hello, -n!' -n

if [ "$failures" -ne 0 ]; then
  printf '%s case(s) failed\n' "$failures" >&2
  exit 1
fi
