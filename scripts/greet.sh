#!/bin/sh
# Print a greeting for the first argument, or for "world" when none is given.
set -eu

if [ "$#" -eq 0 ]; then
  name=world
else
  name=$1
fi

printf 'Hello, %s!\n' "$name"
