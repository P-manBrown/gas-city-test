#!/bin/sh
# Print "Hello, <name>!" for the first argument, or "Hello, world!" when it is missing or empty.
set -eu

name=${1:-world}
printf 'Hello, %s!\n' "$name"
