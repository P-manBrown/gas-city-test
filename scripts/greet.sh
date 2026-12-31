#!/bin/sh
# Print a greeting for the first argument, or for "world" when none is given.

if [ "$#" -gt 0 ]; then
  name=$1
else
  name=world
fi

printf 'Hello, %s!\n' "$name"
