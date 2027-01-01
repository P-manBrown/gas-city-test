#!/bin/sh
# Prints "Hello, <name>!" for the first argument, or "Hello, world!" without arguments.
# When the first argument is exactly -u, it is removed and the whole line is
# printed in upper case ("HELLO, <NAME>!"); -u in any later position is a name
# or is ignored, like any other argument.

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
