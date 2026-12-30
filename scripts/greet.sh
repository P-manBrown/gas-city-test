#!/bin/sh
# Print a greeting for the first argument, or for "world" when none is given.
name=${1:-world}
printf 'Hello, %s!\n' "$name"
