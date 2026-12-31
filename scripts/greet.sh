#!/bin/sh
# Print a greeting for the first argument, or for "world" when none is given.
# With -u as the first argument, print the greeting in upper case.
set -eu

upper=0
if [ "${1-}" = '-u' ]; then
  upper=1
  shift
fi

if [ "$upper" -eq 1 ]; then
  printf 'Hello, %s!\n' "${1:-world}" | tr '[:lower:]' '[:upper:]'
else
  printf 'Hello, %s!\n' "${1:-world}"
fi
