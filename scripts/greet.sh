#!/bin/sh
# Prints a greeting to standard output.
#
# Usage: greet.sh [name]
#   With a name:    prints "Hello, <name>!"
#   Without a name: prints "Hello, world!"
# Arguments after the first are ignored. An empty first argument still counts
# as a name, so `greet.sh ''` prints "Hello, !".

if [ "$#" -ge 1 ]; then
  name=$1
else
  name=world
fi
printf 'Hello, %s!\n' "$name"
