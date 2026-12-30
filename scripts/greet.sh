#!/bin/sh
# Print a greeting for the first argument, or for "world" when no argument is given.
# An empty argument is still an argument, so it greets an empty name.

name=${1-world}
printf 'Hello, %s!\n' "$name"
