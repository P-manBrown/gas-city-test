#!/bin/sh
# Test for greet.sh: compare exact stdout (including the trailing newline) and exit code.

dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
script="$dir/greet.sh"
failures=0
nl='
'

# Usage: check <case name> <expected output> [args for greet.sh...]
check() {
  check_name=$1
  check_expected=$2
  shift 2
  # The sentinel "x" keeps command substitution from dropping the trailing newline.
  check_out=$(sh "$script" "$@"; printf 'x%s' "$?")
  check_status=${check_out##*x}
  check_actual=${check_out%x*}
  if [ "$check_actual" = "$check_expected" ] && [ "$check_status" = 0 ]; then
    return 0
  fi
  {
    printf 'FAIL: %s\n' "$check_name"
    printf '  expected: '
    printf '%s' "$check_expected" | od -c | head -n 5
    printf '  actual (exit %s): ' "$check_status"
    printf '%s' "$check_actual" | od -c | head -n 5
  } >&2
  failures=$((failures + 1))
}

check 'with a name' "Hello, Alice!$nl" Alice
check 'without an argument' "Hello, world!$nl"

if [ "$failures" -eq 0 ]; then
  exit 0
fi
exit 1
