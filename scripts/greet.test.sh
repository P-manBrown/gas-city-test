#!/bin/sh
# Test scripts/greet.sh: compare stdout (including the trailing newline) and
# the exit code for named, no-argument and upper case (-u) invocations.

greet="$(dirname "$0")/greet.sh"
failures=0
total=0

# check <case name> <expected stdout> [greet.sh args...]
check() {
  check_name=$1
  check_expected=$2
  shift 2
  total=$((total + 1))
  # Append a sentinel "x" so that $(...) does not strip the trailing newline.
  check_actual=$(
    sh "$greet" "$@"
    check_status=$?
    printf 'x'
    exit "$check_status"
  )
  check_status=$?
  check_actual=${check_actual%x}
  if [ "$check_actual" != "$check_expected" ] || [ "$check_status" -ne 0 ]; then
    failures=$((failures + 1))
    {
      printf 'FAIL: %s\n' "$check_name"
      printf '  expected: %s (exit 0)\n' "$(printf '%s' "$check_expected" | od -c | head -n 1)"
      printf '  actual:   %s (exit %s)\n' "$(printf '%s' "$check_actual" | od -c | head -n 1)" "$check_status"
    } >&2
  fi
}

nl='
'
check "with name" "Hello, Alice!$nl" Alice
check "without arguments" "Hello, world!$nl"
check "upper case with name" "HELLO, ALICE!$nl" -u Alice
check "upper case without arguments" "HELLO, WORLD!$nl" -u

if [ "$failures" -ne 0 ]; then
  printf '%s of %s checks failed\n' "$failures" "$total" >&2
  exit 1
fi
printf 'all %s checks passed\n' "$total"
