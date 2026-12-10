#!/bin/sh
# Test count.sh: run every case, print ok/FAIL per case, exit 1 if any case fails.
set -u

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
count=$script_dir/count.sh
failures=0

# check <case-name> <expected-stdout> [count.sh arguments...]
check() {
  case_name=$1
  expected=$2
  shift 2
  actual=$(sh "$count" "$@")
  status=$?
  if [ "$status" -eq 0 ] && [ "$actual" = "$expected" ]; then
    printf 'ok %s\n' "$case_name"
  else
    failures=$((failures + 1))
    printf 'FAIL %s\n' "$case_name"
    printf '  expected: stdout [%s] status 0\n  actual:   stdout [%s] status %s\n' \
      "$expected" "$actual" "$status" >&2
  fi
}

check no-arguments 0
check one-argument 1 a
check three-arguments 3 a b c
check argument-with-space 1 'a b'
check empty-argument 1 ''
check option-like-argument 1 -n

[ "$failures" -eq 0 ]
