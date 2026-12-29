#!/bin/sh
# Print "Hello, <name>!" for the first argument, or "Hello, world!" when no
# argument is given.
set -eu

# Decide the name. Check $# first so that set -u never reads an unset $1.
if [ "$#" -eq 0 ]; then
  name=world
else
  name=$1
fi

# Print the greeting. printf is used because echo treats "-n" and "\" differently across shells.
printf 'Hello, %s!\n' "$name"
