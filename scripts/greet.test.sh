#!/bin/sh
# Run greet.sh as a subprocess and check its output for each case.
dir=$(dirname "$0")
failures=0

assert_eq() {
  if [ "$2" = "$3" ]; then
    printf 'ok - %s\n' "$1"
  else
    printf 'not ok - %s\n' "$1"
    printf '  expected: %s\n' "$2"
    printf '  actual:   %s\n' "$3"
    failures=$((failures + 1))
  fi
}

assert_eq "no argument greets world" "Hello, world!" "$(sh "$dir/greet.sh")"
assert_eq "one argument greets that name" "Hello, Alice!" "$(sh "$dir/greet.sh" Alice)"
assert_eq "-u alone greets world in upper case" "HELLO, WORLD!" "$(sh "$dir/greet.sh" -u)"
assert_eq "-u with a name greets that name in upper case" "HELLO, ALICE!" "$(sh "$dir/greet.sh" -u Alice)"

if [ "$failures" -ne 0 ]; then
  exit 1
fi
exit 0
