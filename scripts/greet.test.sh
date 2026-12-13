#!/bin/sh
# Tests for greet.sh. Exits 0 when every case passes, 1 otherwise.
set -u

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd) || exit 1
failures=0

# check <name> <expected> <actual>
check() {
  if [ "$2" = "$3" ]; then
    printf 'ok   %s\n' "$1"
  else
    printf 'FAIL %s\n  expected: %s\n  actual:   %s\n' "$1" "$2" "$3"
    failures=$((failures + 1))
  fi
}

check 'with name' 'Hello, Alice!' "$(sh "$script_dir/greet.sh" Alice)"
check 'without argument' 'Hello, world!' "$(sh "$script_dir/greet.sh")"
check 'empty argument' 'Hello, world!' "$(sh "$script_dir/greet.sh" '')"
check 'name with spaces' 'Hello, Ada Lovelace!' "$(sh "$script_dir/greet.sh" 'Ada Lovelace')"
check 'upper with name' 'HELLO, ALICE!' "$(sh "$script_dir/greet.sh" -u Alice)"
check 'upper without name' 'HELLO, WORLD!' "$(sh "$script_dir/greet.sh" -u)"
check 'upper empty name' 'HELLO, WORLD!' "$(sh "$script_dir/greet.sh" -u '')"
check 'upper name with spaces' 'HELLO, ADA LOVELACE!' "$(sh "$script_dir/greet.sh" -u 'Ada Lovelace')"
check 'double dash ends options' 'Hello, -u!' "$(sh "$script_dir/greet.sh" -- -u)"

# An unknown option must fail with status 2 and print nothing on stdout.
out=$(sh "$script_dir/greet.sh" -x 2>/dev/null)
status=$?
check 'unknown option status' '2' "$status"
check 'unknown option stdout' '' "$out"

[ "$failures" -eq 0 ] || exit 1
