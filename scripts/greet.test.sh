#!/bin/sh
# Self-contained POSIX sh test for greet.sh. Runs from any directory.
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
total=0
failures=0

# assert_output <description> <expected> [args...]
# Runs greet.sh with the given args and checks its exit status and stdout.
assert_output() {
  description=$1
  expected=$2
  shift 2
  total=$((total + 1))
  status=0
  actual=$(sh "$script_dir/greet.sh" "$@") || status=$?
  if [ "$status" -eq 0 ] && [ "$actual" = "$expected" ]; then
    printf 'ok - %s\n' "$description"
  else
    failures=$((failures + 1))
    printf 'not ok - %s\n' "$description"
    printf '  expected: %s (exit 0)\n' "$expected"
    printf '  actual:   %s (exit %s)\n' "$actual" "$status"
  fi
}

assert_output "no argument prints Hello, world!" "Hello, world!"
assert_output "Alice prints Hello, Alice!" "Hello, Alice!" Alice

printf '%s passed, %s failed, %s total\n' "$((total - failures))" "$failures" "$total"
[ "$failures" -eq 0 ] || exit 1
