#!/bin/sh
# Tests for greet.sh. Run from anywhere with: sh scripts/greet.test.sh

script_dir=$(cd "$(dirname "$0")" && pwd)
greet="$script_dir/greet.sh"
failures=0

# assert_output <description> <expected> [args...]
# Runs greet.sh with args and checks that stdout is exactly <expected> plus one
# newline and that the exit status is 0. The trailing "exit=" marker keeps the
# newline count visible, because command substitution strips trailing newlines.
assert_output() {
  description=$1
  expected=$2
  shift 2
  actual=$(sh "$greet" "$@"; printf 'exit=%s\n' "$?")
  want=$(printf '%s\nexit=0\n' "$expected")
  if [ "$actual" = "$want" ]; then
    printf 'ok - %s\n' "$description"
  else
    printf 'FAIL - %s\n  want: %s\n  got:  %s\n' "$description" "$want" "$actual"
    failures=$((failures + 1))
  fi
}

assert_output "no argument greets the world" "Hello, world!"
assert_output "first argument is the name" "Hello, Alice!" Alice
assert_output "-u upper-cases the default greeting" "HELLO, WORLD!" -u
assert_output "-u upper-cases the greeting with a name" "HELLO, ALICE!" -u Alice

if [ "$failures" -ne 0 ]; then
  printf '%s test(s) failed\n' "$failures"
  exit 1
fi
printf 'all tests passed\n'
