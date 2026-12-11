#!/bin/sh
# Print a greeting for the first argument, or for "world" when it is absent or empty.
set -eu

name=${1:-world}
printf 'Hello, %s!\n' "$name"
