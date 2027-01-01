#!/bin/sh
# Tests for greet.sh: the greeting with a name and without arguments,
# and the upper-case greeting with -u, with a name and without one.
# Exits 0 when every case passes and 1 when any case fails.

script_dir=$(dirname -- "$0")
greet="$script_dir/greet.sh"
nl='
'
failures=0

# check <case name> <expected line> [greet.sh arguments...]
check() {
  case_name=$1
  expected=$2
  shift 2
  # Append the exit status after a sentinel so that command substitution
  # keeps the trailing newline of the output.
  output=$(sh "$greet" "$@"; printf '.%s' "$?")
  status=${output##*.}
  actual=${output%.*}
  if [ "$status" -eq 0 ] && [ "$actual" = "$expected$nl" ]; then
    printf 'ok - %s\n' "$case_name"
  else
    printf 'not ok - %s\n' "$case_name"
    printf '  expected (exit 0): %s' "$expected$nl" >&2
    printf '  actual (exit %s): %s\n' "$status" "$actual" >&2
    failures=$((failures + 1))
  fi
}

check 'greets the given name' 'Hello, Alice!' Alice
check 'greets world without arguments' 'Hello, world!'
check 'greets the given name in upper case with -u' 'HELLO, ALICE!' -u Alice
check 'greets world in upper case with only -u' 'HELLO, WORLD!' -u

if [ "$failures" -ne 0 ]; then
  exit 1
fi
