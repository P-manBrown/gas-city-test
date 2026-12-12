#!/bin/sh
# Tests for greet.sh. Usage: sh scripts/greet.test.sh
# Prints one "ok"/"not ok" line per case and a summary line.
# Exits 0 when every case passes and 1 when any case fails.

dir=$(dirname "$0")
failures=0
total=0

# check DESCRIPTION EXPECTED [ARGS...]
# Runs greet.sh with ARGS and compares its stdout and exit status.
check() {
  desc=$1
  expected=$2
  shift 2
  total=$((total + 1))
  actual=$(sh "$dir/greet.sh" "$@")
  status=$?
  if [ "$status" -eq 0 ] && [ "$actual" = "$expected" ]; then
    printf 'ok - %s\n' "$desc"
  else
    failures=$((failures + 1))
    printf 'not ok - %s\n' "$desc"
    printf '  expected: %s (exit 0)\n' "$expected"
    printf '  actual:   %s (exit %s)\n' "$actual" "$status"
  fi
}

check "no argument greets world" "Hello, world!"
check "one name" "Hello, Alice!" Alice
check "name with spaces" "Hello, Ada Lovelace!" "Ada Lovelace"
check "extra arguments are ignored" "Hello, Ada!" Ada Bob
check "empty argument greets world" "Hello, world!" ""
check "special characters are printed literally" 'Hello, -n%s\t!' '-n%s\t'
check "-u greets world in upper case" "HELLO, WORLD!" -u
check "-u upper-cases the name" "HELLO, ALICE!" -u Alice
check "-u upper-cases a name with spaces" "HELLO, ADA LOVELACE!" -u "Ada Lovelace"
check "-u with an empty argument greets world" "HELLO, WORLD!" -u ""
check "-u ignores extra arguments" "HELLO, ADA!" -u Ada Bob
check "-u after the name is not an option" "Hello, Alice!" Alice -u
check "-U is a name, not an option" "Hello, -U!" -U
check "-u keeps special characters literal" 'HELLO, -N%S\T!' -u '-n%s\t'

if [ "$failures" -eq 0 ]; then
  printf '# all %s cases passed\n' "$total"
  exit 0
fi
printf '# %s of %s cases failed\n' "$failures" "$total"
exit 1
