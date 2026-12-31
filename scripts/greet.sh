#!/bin/sh
# Prints a greeting to standard output.
#
# Usage: greet.sh [-u] [name]
#   With a name:    prints "Hello, <name>!"
#   Without a name: prints "Hello, world!"
#   -u:             prints the whole greeting in upper case, so
#                   `greet.sh -u Alice` prints "HELLO, ALICE!" and
#                   `greet.sh -u` prints "HELLO, WORLD!"
# -u is an option only when it is exactly the first argument. Any other first
# argument (such as -U, -ux or --) is taken as the name, and so is a second -u
# (`greet.sh -u -u` prints "HELLO, -U!").
# Arguments after the name are ignored. An empty name still counts as a name,
# so `greet.sh ''` prints "Hello, !".

upper=0
if [ "$#" -ge 1 ] && [ "$1" = -u ]; then
  upper=1
  shift
fi

if [ "$#" -ge 1 ]; then
  name=$1
else
  name=world
fi

if [ "$upper" -eq 1 ]; then
  printf 'Hello, %s!\n' "$name" | tr '[:lower:]' '[:upper:]'
else
  printf 'Hello, %s!\n' "$name"
fi
