#!/bin/sh
# Print a greeting for the first argument, or for "world" when no argument is given.
# With -u as the first argument, print the whole greeting in upper case (ASCII only).
set -eu

upper=0
# Only an exact -u in the first position is an option; anything else stays a name.
case ${1-} in
  -u)
    upper=1
    shift
    ;;
esac

# ${1-world} keeps an empty first argument as the name; only a missing one falls back.
name=${1-world}
if [ "$upper" -eq 1 ]; then
  # LC_ALL=C limits the conversion to ASCII a-z whatever the locale is.
  printf 'Hello, %s!\n' "$name" | LC_ALL=C tr '[:lower:]' '[:upper:]'
else
  printf 'Hello, %s!\n' "$name"
fi
