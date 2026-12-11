#!/bin/sh
# Tests for greet.sh. Run with: sh scripts/greet.test.sh
set -u

dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
greet="$dir/greet.sh"
failures=0

# check DESC EXPECTED [ARGS...]: run greet.sh with ARGS and compare stdout and exit status.
check() {
  desc=$1
  expected=$2
  shift 2
  actual=$(sh "$greet" "$@")
  status=$?
  if [ "$status" -eq 0 ] && [ "$actual" = "$expected" ]; then
    printf 'ok - %s\n' "$desc"
  else
    printf 'not ok - %s\n' "$desc"
    printf '  expected: %s (exit 0)\n  actual:   %s (exit %s)\n' "$expected" "$actual" "$status"
    failures=$((failures + 1))
  fi
}

check 'no argument greets world' 'Hello, world!'
check 'name argument greets name' 'Hello, Alice!' Alice
check 'empty argument greets world' 'Hello, world!' ''
check 'name with spaces is kept intact' 'Hello, Jane Doe!' 'Jane Doe'
check 'extra arguments are ignored' 'Hello, Alice!' Alice Bob

# check_usage_error DESC [ARGS...]: run greet.sh with ARGS and expect exit status 2 and no stdout.
check_usage_error() {
  desc=$1
  shift
  actual=$(sh "$greet" "$@" 2>/dev/null)
  status=$?
  if [ "$status" -eq 2 ] && [ -z "$actual" ]; then
    printf 'ok - %s\n' "$desc"
  else
    printf 'not ok - %s\n' "$desc"
    printf '  expected: no output (exit 2)\n  actual:   %s (exit %s)\n' "$actual" "$status"
    failures=$((failures + 1))
  fi
}

check 'upper-case option without name greets WORLD' 'HELLO, WORLD!' -u
check 'upper-case option with name' 'HELLO, ALICE!' -u Alice
check 'upper-case option with empty argument greets WORLD' 'HELLO, WORLD!' -u ''
check 'upper-case option keeps spaces' 'HELLO, JANE DOE!' -u 'Jane Doe'
check 'option after name is an ignored extra argument' 'Hello, Alice!' Alice -u
check 'double dash lets a name start with a dash' 'Hello, -u!' -- -u
check_usage_error 'unknown option is a usage error' -x

[ "$failures" -eq 0 ]
