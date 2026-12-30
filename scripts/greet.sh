#!/bin/sh
# Print a greeting for the first argument, or for "world" when none is given.
# With -u, print the greeting converted to upper case.
upper=0
if [ "${1:-}" = "-u" ]; then
  upper=1
  shift
fi
name=${1:-world}
if [ "$upper" -eq 1 ]; then
  printf 'Hello, %s!\n' "$name" | tr '[:lower:]' '[:upper:]'
else
  printf 'Hello, %s!\n' "$name"
fi
