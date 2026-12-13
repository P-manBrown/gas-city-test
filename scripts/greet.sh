#!/bin/sh
# Print "Hello, <name>!" for the first argument, or "Hello, world!" when it is missing or empty.

# Keep all argument handling in this one place so later options (such as -u) have a single spot to change.
name=${1:-world}

printf 'Hello, %s!\n' "$name"
