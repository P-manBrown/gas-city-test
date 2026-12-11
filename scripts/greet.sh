#!/bin/sh
# Print "Hello, <name>!" for the first argument, or "Hello, world!" when no
# argument is given. Extra arguments are ignored.

# ${1-world} falls back only when $1 is unset ($# -eq 0); an empty first
# argument is kept, so `greet.sh ""` prints "Hello, !".
name=${1-world}

printf 'Hello, %s!\n' "$name"
