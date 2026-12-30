#!/bin/sh
# Print "Hello, <first argument>!", or "Hello, world!" when no argument is given.
# With -u as the first argument, drop it and print the greeting in upper case.
set -eu

upper=false
if [ "$#" -gt 0 ] && [ "$1" = -u ]; then
  upper=true
  shift
fi

if [ "$#" -eq 0 ]; then
  name=world
else
  name=$1
fi

if [ "$upper" = true ]; then
  printf 'Hello, %s!\n' "$name" | tr '[:lower:]' '[:upper:]'
else
  printf 'Hello, %s!\n' "$name"
fi
