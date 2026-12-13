#!/bin/sh
# Print "Hello, <name>!" for the first argument, or "Hello, world!" without one.
set -eu

# The default applies only when no argument is given; "" is still a name.
if [ "$#" -eq 0 ]; then
  name=world
else
  name=$1
fi

printf 'Hello, %s!\n' "$name"
