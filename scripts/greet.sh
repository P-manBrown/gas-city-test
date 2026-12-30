#!/bin/sh
# Print a greeting for the given name (default: world).
# The name is passed as a %s argument so it is printed literally.
name=${1:-world}
printf 'Hello, %s!\n' "$name"
