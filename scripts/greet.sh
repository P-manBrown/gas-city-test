#!/bin/sh
# Print a greeting for the first operand, or for "world" when it is missing
# or empty. Operands after the first are ignored.
#
# Usage: greet.sh [-u] [name]
#   -u  Print the greeting in upper case.

upper=0
while getopts u opt; do
  case $opt in
    u) upper=1 ;;
    *)
      printf 'usage: greet.sh [-u] [name]\n' >&2
      exit 2
      ;;
  esac
done
shift $((OPTIND - 1))

name=${1:-world}

# Use printf with a fixed format so "%" and "\" in the name print literally.
if [ "$upper" -eq 1 ]; then
  printf 'Hello, %s!\n' "$name" | tr '[:lower:]' '[:upper:]'
else
  printf 'Hello, %s!\n' "$name"
fi
