#!/bin/sh
# Prints the notes of one version from a markdown file: the section under `## X.Y.Z` or
# `## [X.Y.Z] - date`, up to the next `## `. With MAX_CHARS, also checks the length.
# Exit 1: section missing or empty. Exit 2: longer than MAX_CHARS.
set -eu

FILE=${1:?usage: scripts/release-notes.sh FILE X.Y.Z [MAX_CHARS]}
VERSION=${2:?usage: scripts/release-notes.sh FILE X.Y.Z [MAX_CHARS]}
MAX_CHARS=${3:-}

NOTES=$(awk -v v="$VERSION" '
  /^## / {
    if (found) exit
    heading = substr($0, 4)
    found = (heading == v || index(heading, "[" v "]") == 1)
    next
  }
  found { print }
' "$FILE" | sed '/./,$!d')

if [ -z "$NOTES" ]; then
  echo "$FILE has no notes for version $VERSION" >&2
  exit 1
fi

if [ -n "$MAX_CHARS" ] && [ "$(printf '%s' "$NOTES" | LC_ALL=C.UTF-8 wc -m)" -gt "$MAX_CHARS" ]; then
  echo "$FILE notes for $VERSION are longer than $MAX_CHARS characters" >&2
  exit 2
fi

printf '%s\n' "$NOTES"
