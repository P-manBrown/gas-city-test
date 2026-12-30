#!/bin/sh
# Run greet.sh with sh for each case and report ok / not ok.
set -eu

script_dir=$(dirname -- "$0")
greet="$script_dir/greet.sh"
failures=0

# check <case name> <expected output> [greet.sh arguments...]
check() {
  case_name=$1
  expected=$2
  shift 2
  # Capture the exit status here so that set -e does not stop the run.
  if actual=$(sh "$greet" "$@"); then
    status=0
  else
    status=$?
  fi
  if [ "$status" -eq 0 ] && [ "$actual" = "$expected" ]; then
    printf 'ok - %s\n' "$case_name"
  else
    printf 'not ok - %s\n' "$case_name"
    printf '  expected: %s (exit 0)\n' "$expected"
    printf '  actual:   %s (exit %s)\n' "$actual" "$status"
    failures=$((failures + 1))
  fi
}

check 'no argument' 'Hello, world!'
check 'argument Alice' 'Hello, Alice!' Alice
check '-u without argument' 'HELLO, WORLD!' -u
check '-u with argument Alice' 'HELLO, ALICE!' -u Alice

if [ "$failures" -ne 0 ]; then
  exit 1
fi
