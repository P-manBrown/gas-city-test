#!/bin/sh
# Print a greeting for the name given as the first argument (default: world).
# With -u before the name, print the greeting in upper case.
upper=0
if [ "$1" = "-u" ]; then
    upper=1
    shift
fi
name=${1:-world}
greeting=$(printf 'Hello, %s!' "$name")
if [ "$upper" -eq 1 ]; then
    greeting=$(printf '%s' "$greeting" | tr '[:lower:]' '[:upper:]')
fi
printf '%s\n' "$greeting"
