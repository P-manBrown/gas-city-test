#!/bin/sh
# Print a greeting for the first argument, or for "world" when no argument is given.
# An empty argument is still an argument, so it greets an empty name.
# With -u as the first argument, print the greeting in upper case.

upper=
if [ "${1-}" = -u ]; then
  upper=1
  shift
fi

name=${1-world}
if [ -n "$upper" ]; then
  printf 'Hello, %s!\n' "$name" | tr '[:lower:]' '[:upper:]'
else
  printf 'Hello, %s!\n' "$name"
fi
