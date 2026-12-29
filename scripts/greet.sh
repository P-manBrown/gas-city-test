#!/bin/sh
# Print a greeting for the first argument, or for "world" when the first
# argument is missing or empty. Arguments after the first are ignored.

name=${1:-world}

# Use printf with a fixed format so "%" and "\" in the name print literally.
printf 'Hello, %s!\n' "$name"
