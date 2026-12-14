#!/bin/sh
# Print "Hello, <name>!" for the first argument, or "Hello, world!" when it is missing or empty.
# With -u as the first argument, print the whole greeting in upper case and take the name from the next argument.

# Keep all argument handling in this one place; move to getopts when more options are added.
upper=0
case ${1-} in
  -u)
    upper=1
    shift
    ;;
esac
name=${1:-world}

if [ "$upper" -eq 1 ]; then
  # LC_ALL=C limits the conversion to ASCII a-z so the output does not depend on the locale.
  printf 'Hello, %s!\n' "$name" | LC_ALL=C tr '[:lower:]' '[:upper:]'
else
  printf 'Hello, %s!\n' "$name"
fi
