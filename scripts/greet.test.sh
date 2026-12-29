#!/bin/sh
# Tests for greet.sh. Run from anywhere: sh scripts/greet.test.sh
set -eu

script_dir=$(dirname "$0")
greet="$script_dir/greet.sh"
failures=0

# assert_output <description> <expected> <command> [args...]
# Run the command, compare its standard output with the expected value, and
# count a failure when they differ or when the command exits non-zero.
assert_output() {
  description=$1
  expected=$2
  shift 2
  # Capture the exit status inside an if so that set -e does not stop the run.
  if actual=$("$@"); then
    status=0
  else
    status=$?
  fi
  if [ "$status" -eq 0 ] && [ "$actual" = "$expected" ]; then
    printf 'PASS: %s\n' "$description"
  else
    printf 'FAIL: %s\n' "$description"
    printf '  expected: %s\n' "$expected"
    printf '  actual:   %s\n' "$actual"
    printf '  exit status: %s\n' "$status"
    failures=$((failures + 1))
  fi
}

assert_output "no argument prints Hello, world!" "Hello, world!" sh "$greet"
assert_output "name argument prints Hello, Alice!" "Hello, Alice!" sh "$greet" Alice
assert_output "-u prints HELLO, WORLD!" "HELLO, WORLD!" sh "$greet" -u
assert_output "-u with a name prints HELLO, ALICE!" "HELLO, ALICE!" sh "$greet" -u Alice

if [ "$failures" -ne 0 ]; then
  printf '%s test(s) failed\n' "$failures"
  exit 1
fi
