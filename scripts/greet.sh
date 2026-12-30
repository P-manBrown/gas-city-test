#!/bin/sh
# Print "Hello, <first argument>!", or "Hello, world!" when no argument is given.
set -eu

if [ "$#" -eq 0 ]; then
  name=world
else
  name=$1
fi
printf 'Hello, %s!\n' "$name"
