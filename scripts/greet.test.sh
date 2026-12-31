#!/bin/sh
# Check that greet.sh greets the given name, or "world" when none is given.
set -eu

script="$(dirname -- "$0")/greet.sh"
failures=0

# check <name> <expected> [args...]: run greet.sh with args and compare stdout.
check() {
  name=$1
  expected=$2
  shift 2
  actual=$(sh "$script" "$@")
  if [ "$actual" = "$expected" ]; then
    printf 'ok - %s\n' "$name"
  else
    printf 'not ok - %s\n' "$name"
    printf '  expected: %s\n' "$expected"
    printf '  actual:   %s\n' "$actual"
    failures=$((failures + 1))
  fi
}

check 'no argument greets world' 'Hello, world!'
check 'name argument greets the name' 'Hello, Alice!' Alice

if [ "$failures" -ne 0 ]; then
  exit 1
fi
