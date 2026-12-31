#!/bin/sh
# Print a greeting for the first argument, or for "world" when none is given.
set -eu

printf 'Hello, %s!\n' "${1:-world}"
