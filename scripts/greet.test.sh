#!/bin/sh
# Tests for greet.sh. Run with: sh scripts/greet.test.sh
# Prints one "ok" or "FAIL" line per case and exits 1 if any case fails.
dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd) || exit 1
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

check 'greets the given name' 'Hello, Alice!' "$(sh "$dir/greet.sh" Alice)"
check 'greets the world without arguments' 'Hello, world!' "$(sh "$dir/greet.sh")"
check 'greets the given name in upper case with -u' 'HELLO, ALICE!' "$(sh "$dir/greet.sh" -u Alice)"
check 'greets the world in upper case with -u alone' 'HELLO, WORLD!' "$(sh "$dir/greet.sh" -u)"

[ "$failures" -eq 0 ] || exit 1
exit 0
