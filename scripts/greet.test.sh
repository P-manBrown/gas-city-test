#!/bin/sh
# Check the output and exit status of greet.sh for each test case.
greet=$(dirname "$0")/greet.sh
failures=0

# check_case <expected> [args...]: run greet.sh and compare its output.
check_case() {
  expected=$1
  shift
  actual=$(sh "$greet" "$@")
  status=$?
  if [ "$actual" != "$expected" ] || [ "$status" -ne 0 ]; then
    echo "FAIL: expected '$expected' (exit 0), got '$actual' (exit $status)" >&2
    failures=$((failures + 1))
  fi
}

check_case 'Hello, Alice!' Alice
check_case 'Hello, world!'
check_case 'HELLO, ALICE!' -u Alice
check_case 'HELLO, WORLD!' -u

if [ "$failures" -eq 0 ]; then
  exit 0
fi
exit 1
