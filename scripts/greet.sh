#!/bin/sh
# Print a greeting for the first argument, or for "world" when no argument is given.
set -eu

# ${1-world} keeps an empty first argument as the name; only a missing one falls back.
name=${1-world}
printf 'Hello, %s!\n' "$name"
