#!/bin/sh
# Print a greeting for the first argument, or for "world" when none is given.
if [ "$#" -ge 1 ]; then
  name=$1
else
  name=world
fi
printf 'Hello, %s!\n' "$name"
