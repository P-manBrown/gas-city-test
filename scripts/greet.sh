#!/bin/sh
# Print "Hello, NAME!" for the first argument, or "Hello, world!" when it is
# missing or empty. Extra arguments are ignored.
# Usage: greet.sh [NAME]

printf 'Hello, %s!\n' "${1:-world}"
