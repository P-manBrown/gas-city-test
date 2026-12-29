#!/bin/sh
# Tests for greet.sh. Works from any working directory:
#   sh scripts/greet.test.sh
# Exits 1 if any case fails, 0 otherwise.

# Locate greet.sh relative to this file, not the caller's directory.
script_dir=$(cd "$(dirname "$0")" && pwd)
failures=0

# assert_output <expected> [args...]
# Run greet.sh with the given args and compare its stdout with <expected>.
# Prints PASS to stdout on a match; prints FAIL to stderr and counts the
# failure on a mismatch.
assert_output() {
  expected=$1
  shift
  if [ "$#" -eq 0 ]; then
    description='no argument'
  else
    description="args: $*"
  fi
  actual=$(sh "$script_dir/greet.sh" "$@")
  if [ "$actual" = "$expected" ]; then
    printf 'PASS: %s\n' "$description"
  else
    printf "FAIL: %s: expected '%s', got '%s'\n" \
      "$description" "$expected" "$actual" >&2
    failures=$((failures + 1))
  fi
}

assert_output 'Hello, world!'
assert_output 'Hello, Alice!' Alice
assert_output 'HELLO, WORLD!' -u
assert_output 'HELLO, ALICE!' -u Alice

if [ "$failures" -ne 0 ]; then
  printf '%s case(s) failed\n' "$failures" >&2
  exit 1
fi
printf 'All cases passed\n'
exit 0
