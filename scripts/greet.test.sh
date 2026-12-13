#!/bin/sh
# Tests for greet.sh. Runs every case, then exits 1 if any case failed.
# Only set -u: set -e would abort on the first failing case before the report.
set -u

script_dir=$(dirname "$0")
greet="$script_dir/greet.sh"
failures=0

# assert_eq <description> <expected> <actual>
assert_eq() {
  if [ "$2" = "$3" ]; then
    printf 'ok: %s\n' "$1"
  else
    printf "FAIL: %s: expected '%s', got '%s'\n" "$1" "$2" "$3" >&2
    failures=$((failures + 1))
  fi
}

# check_greet <description> <expected> [greet.sh arguments...]
# Runs greet.sh with the given arguments; a non-zero exit counts as a failure.
check_greet() {
  description=$1
  expected=$2
  shift 2
  actual=$(sh "$greet" "$@")
  status=$?
  if [ "$status" -ne 0 ]; then
    printf 'FAIL: %s: greet.sh exited with status %s\n' "$description" "$status" >&2
    failures=$((failures + 1))
    return 0
  fi
  assert_eq "$description" "$expected" "$actual"
}

# check_status <description> <expected-status> [greet.sh arguments...]
# Runs greet.sh with stdout and stderr discarded and checks only its exit status.
check_status() {
  description=$1
  expected=$2
  shift 2
  sh "$greet" "$@" >/dev/null 2>&1
  status=$?
  assert_eq "$description" "$expected" "$status"
}

check_greet 'no argument greets world' 'Hello, world!'
check_greet 'one argument greets that name' 'Hello, Alice!' Alice
check_greet 'name with a space is kept intact' 'Hello, Ada Lovelace!' 'Ada Lovelace'
check_greet 'option -u with no name greets WORLD' 'HELLO, WORLD!' -u
check_greet 'option -u upper-cases the whole greeting' 'HELLO, ALICE!' -u Alice
check_greet 'option -u keeps a name with a space intact' 'HELLO, ADA LOVELACE!' -u 'Ada Lovelace'
check_greet 'double dash ends the options' 'Hello, -u!' -- -u
check_status 'unknown option exits with status 2' 2 -x

if [ "$failures" -gt 0 ]; then
  printf '%s test case(s) failed\n' "$failures" >&2
  exit 1
fi
printf 'all test cases passed\n'
