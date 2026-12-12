#!/bin/sh
# Print "Hello, NAME!" for NAME, or "Hello, world!" when NAME is missing or
# empty. Extra arguments are ignored.
# Usage: greet.sh [-u] [NAME]
# -u prints the whole greeting in upper case. It must be the first argument;
# in any other position, or in any other spelling, it is not an option.

greet() {
  printf 'Hello, %s!\n' "${1:-world}"
}

case ${1-} in
  -u)
    shift
    greet "$@" | tr '[:lower:]' '[:upper:]'
    ;;
  *)
    greet "$@"
    ;;
esac
