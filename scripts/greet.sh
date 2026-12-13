#!/bin/sh
# Print a greeting for the first argument, or for "world" when none is given.
# With -u, print the whole greeting in upper case.
set -eu

upper=false
while getopts u opt; do
  case $opt in
    u) upper=true ;;
    *)
      printf 'usage: greet.sh [-u] [name]\n' >&2
      exit 2
      ;;
  esac
done
shift $((OPTIND - 1))

name=${1:-world}
greeting=$(printf 'Hello, %s!' "$name")
if [ "$upper" = true ]; then
  printf '%s\n' "$greeting" | tr '[:lower:]' '[:upper:]'
else
  printf '%s\n' "$greeting"
fi
