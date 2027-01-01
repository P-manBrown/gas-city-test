#!/bin/sh
# Prints "Hello, <name>!" for the first argument, or "Hello, world!" without arguments.

if [ "$#" -eq 0 ]; then
  name=world
else
  name=$1
fi
printf 'Hello, %s!\n' "$name"
