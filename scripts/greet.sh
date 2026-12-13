#!/bin/sh
# Print a greeting for the first operand, or for "world" when it is missing or empty.
# With -u, print the whole greeting in upper case (ASCII letters only).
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
if [ "$upper" -eq 1 ]; then
  printf 'Hello, %s!\n' "$name" | LC_ALL=C tr '[:lower:]' '[:upper:]'
else
  printf 'Hello, %s!\n' "$name"
fi
