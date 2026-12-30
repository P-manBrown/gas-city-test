#!/bin/sh
# Print a greeting for the given name (default: world).
# With -u as the first argument the greeting is printed in upper case.
# The name is passed as a %s argument so it is printed literally.
upper=0
if [ "${1-}" = "-u" ]; then
  upper=1
  shift
fi
name=${1:-world}
if [ "$upper" -eq 1 ]; then
  printf 'Hello, %s!\n' "$name" | tr '[:lower:]' '[:upper:]'
else
  printf 'Hello, %s!\n' "$name"
fi
