#!/bin/sh
# Greet the first argument, or "world"; a leading -u prints the greeting in upper case.
upper=0
if [ "$#" -ge 1 ] && [ "$1" = "-u" ]; then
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
