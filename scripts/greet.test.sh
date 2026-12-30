#!/bin/sh
# Test for greet.sh: checks exact output (including the single trailing
# newline) and the exit code for each case. Exits non-zero on any mismatch.

script_dir=$(dirname "$0")
greet="$script_dir/greet.sh"
failures=0

# check NAME WANT [ARGS...]
# Runs greet.sh with ARGS and compares its output with "WANT\n".
check() {
    name=$1
    want=$2
    shift 2
    # The sentinel "x" keeps the trailing newline from being stripped by
    # command substitution; the exit code is captured inside the substitution.
    actual=$(sh "$greet" "$@"; rc=$?; printf x; exit "$rc")
    status=$?
    expected=$(printf '%s\nx' "$want")
    if [ "$status" -ne 0 ]; then
        printf 'FAIL: %s: exit status %s (expected 0)\n' "$name" "$status" >&2
        failures=$((failures + 1))
    elif [ "$actual" != "$expected" ]; then
        printf 'FAIL: %s\n  expected: %s\n  actual:   %s\n' \
            "$name" "$expected" "$actual" >&2
        failures=$((failures + 1))
    fi
}

check 'with name' 'Hello, Alice!' Alice
check 'without arguments' 'Hello, world!'
check 'upper-case with name' 'HELLO, ALICE!' -u Alice
check 'upper-case without name' 'HELLO, WORLD!' -u

if [ "$failures" -eq 0 ]; then
    echo 'All greet tests passed.'
    exit 0
fi
printf '%s test case(s) failed.\n' "$failures" >&2
exit 1
