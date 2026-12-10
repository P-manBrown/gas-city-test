#!/bin/sh
# Test greet.sh: run every case, report failures on stderr, exit 1 if any fail.
set -u

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
greet=$script_dir/greet.sh
cases=0
failures=0

# check <case-name> <expected-stdout> [greet.sh arguments...]
check() {
  case_name=$1
  expected=$2
  shift 2
  cases=$((cases + 1))
  actual=$("$greet" "$@")
  status=$?
  if [ "$status" -ne 0 ] || [ "$actual" != "$expected" ]; then
    failures=$((failures + 1))
    printf 'FAIL %s: expected stdout [%s] status 0, got stdout [%s] status %s\n' \
      "$case_name" "$expected" "$actual" "$status" >&2
  fi
}

check named 'Hello, Alice!' Alice
check default 'Hello, world!'
check empty-argument 'Hello, world!' ''
check percent-is-data 'Hello, 100%s!' '100%s'

if [ "$failures" -eq 0 ]; then
  printf 'ok: %s cases passed\n' "$cases"
  exit 0
fi
printf 'FAIL: %s of %s cases failed\n' "$failures" "$cases" >&2
exit 1
