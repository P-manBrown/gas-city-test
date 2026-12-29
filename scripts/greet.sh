#!/bin/sh
# Print "Hello, <name>!" for the first argument, or "Hello, world!" when no
# argument is given. With -u as the first argument, print the whole greeting
# in upper case, and take the name from the argument after it.
set -eu

# Decide whether to print in upper case. Only an exact first argument -u is
# an option; any other argument, including one that starts with "-", is a name.
# Check $# first so that set -u never reads an unset $1.
upper=false
if [ "$#" -gt 0 ] && [ "$1" = "-u" ]; then
  upper=true
  shift
fi

# Decide the name. Check $# first so that set -u never reads an unset $1.
if [ "$#" -eq 0 ]; then
  name=world
else
  name=$1
fi

# Print the greeting. printf is used because echo treats "-n" and "\" differently across shells.
if [ "$upper" = true ]; then
  printf 'Hello, %s!\n' "$name" | tr '[:lower:]' '[:upper:]'
else
  printf 'Hello, %s!\n' "$name"
fi
