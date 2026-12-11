#!/bin/sh
# Print a greeting for the first operand, or for "world" when it is absent or empty.
# With -u, print the greeting in upper case.
set -eu

# usage: print the usage line to stderr.
usage() {
  printf 'usage: greet.sh [-u] [name]\n' >&2
}

upper=0
while getopts u opt; do
  case $opt in
    u) upper=1 ;;
    *) usage; exit 2 ;;
  esac
done
shift $((OPTIND - 1))

greeting="Hello, ${1:-world}!"
if [ "$upper" -eq 1 ]; then
  printf '%s\n' "$greeting" | tr '[:lower:]' '[:upper:]'
else
  printf '%s\n' "$greeting"
fi
