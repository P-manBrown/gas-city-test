#!/bin/sh
# Tests for greet.sh: runs each case and exits non-zero if any case differs.
greet="$(dirname "$0")/greet.sh"
failures=0
total=0

# check <description> <expected output> [arguments for greet.sh...]
check() {
  check_desc=$1
  check_want=$2
  shift 2
  total=$((total + 1))
  # The trailing marker keeps the final newline and carries the exit status,
  # because $(...) strips trailing newlines and hides the inner exit status.
  check_actual=$(sh "$greet" "$@"; printf 'x%s' "$?")
  check_expected=$(printf '%s\nx0' "$check_want")
  if [ "$check_actual" != "$check_expected" ]; then
    failures=$((failures + 1))
    {
      printf 'FAIL: %s\n' "$check_desc"
      printf '  expected: %s\n' "$check_expected"
      printf '  actual:   %s\n' "$check_actual"
    } >&2
  fi
}

check 'name given' 'Hello, Alice!' Alice
check 'no argument' 'Hello, world!'
check 'name with a space' 'Hello, Ada Lovelace!' 'Ada Lovelace'
check 'name that looks like an option' 'Hello, -n!' -n
check 'name with a backslash' "$(printf '%s' 'Hello, a\tb!')" 'a\tb'
check '-u with a name' 'HELLO, ALICE!' -u Alice
check '-u without a name' 'HELLO, WORLD!' -u

if [ "$failures" -gt 0 ]; then
  printf '%s of %s cases failed\n' "$failures" "$total" >&2
  exit 1
fi
printf 'ok: %s cases\n' "$total"
exit 0
