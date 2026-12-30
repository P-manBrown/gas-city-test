#!/bin/sh
# Dependency-free POSIX sh tests for greet.sh.
# Usage: sh scripts/greet.test.sh (works from any directory)

script_dir=$(cd "$(dirname "$0")" && pwd)
failures=0

# assert_output <description> <expected> [greet.sh args...]
# Runs greet.sh with the given args and checks its exit status and stdout.
assert_output() {
  description=$1
  expected=$2
  shift 2
  actual=$(sh "$script_dir/greet.sh" "$@")
  status=$?
  if [ "$status" -eq 0 ] && [ "$actual" = "$expected" ]; then
    printf 'ok - %s\n' "$description"
  else
    printf 'not ok - %s\n' "$description"
    printf '  expected: %s (exit 0)\n' "$expected"
    printf '  actual:   %s (exit %s)\n' "$actual" "$status"
    failures=$((failures + 1))
  fi
}

assert_output 'no argument greets the world' 'Hello, world!'
assert_output 'a name argument greets that name' 'Hello, Alice!' Alice
assert_output 'a name with a space stays one name' 'Hello, Ada Lovelace!' 'Ada Lovelace'
assert_output 'an empty argument greets an empty name' 'Hello, !' ''
assert_output '-u alone greets the world in upper case' 'HELLO, WORLD!' -u
assert_output '-u with a name greets that name in upper case' 'HELLO, ALICE!' -u Alice
assert_output '-u with a name with a space stays one name' 'HELLO, ADA LOVELACE!' -u 'Ada Lovelace'
assert_output '-u with an empty argument greets an empty name' 'HELLO, !' -u ''

if [ "$failures" -ne 0 ]; then
  printf '%s test(s) failed\n' "$failures"
  exit 1
fi
