#!/bin/sh
# Print a greeting for the name given as the first argument (default: world).
name=${1:-world}
printf 'Hello, %s!\n' "$name"
