#!/bin/sh
# Prints the body of a release: the title, what is new for the users (WHATS_NEW.md, if the file
# exists) and the changelog (CHANGELOG.md), each the notes of the version of the tag.
# The optional MAX_CHARS limits the length of what is new, for a store that has one.
# Exit 1 or 2: the notes of release-notes.sh are missing or too long.
set -eu

USAGE='usage: scripts/release-body.sh TITLE TAG [MAX_CHARS]'
TITLE=${1:?$USAGE}
TAG=${2:?$USAGE}
MAX_CHARS=${3:-}

VERSION=${TAG#v}
NOTES=$(dirname "$0")/release-notes.sh

echo "# $TITLE $TAG"
echo

if [ -f WHATS_NEW.md ]; then
  echo "## What's new"
  echo
  "$NOTES" WHATS_NEW.md "$VERSION" $MAX_CHARS
  echo
fi

echo "## Changelog"
echo
"$NOTES" CHANGELOG.md "$VERSION"
