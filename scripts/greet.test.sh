#!/bin/sh
# Behavior tests for greet.sh. Run from any directory: sh scripts/greet.test.sh
# No set -e: a failing case must be counted, not abort the run.
set -u

script_dir=$(dirname -- "$0")
greet="$script_dir/greet.sh"
failures=0

# check NAME EXPECTED_STDOUT EXPECTED_STATUS [ARGS...]
# Runs greet.sh directly (not via sh) so a missing exec bit or a bad shebang fails.
# $(...) strips trailing newlines, so the newline itself is checked by hand.
check() {
  case_name=$1
  expected_out=$2
  expected_status=$3
  shift 3
  actual_status=0
  actual_out=$("$greet" "$@") || actual_status=$?
  if [ "$actual_out" != "$expected_out" ] || [ "$actual_status" != "$expected_status" ]; then
    printf 'FAIL: %s\n  expected: stdout=%s status=%s\n  actual:   stdout=%s status=%s\n' \
      "$case_name" "$expected_out" "$expected_status" "$actual_out" "$actual_status" >&2
    failures=$((failures + 1))
  fi
}

check "no argument" "Hello, world!" 0
check "argument Alice" "Hello, Alice!" 0 Alice
check "option -u without name" "HELLO, WORLD!" 0 -u
check "option -u with Alice" "HELLO, ALICE!" 0 -u Alice
check "-u after name is ignored" "Hello, Alice!" 0 Alice -u

if [ "$failures" -ne 0 ]; then
  printf '%s case(s) failed\n' "$failures" >&2
  exit 1
fi
printf 'all cases passed\n'
