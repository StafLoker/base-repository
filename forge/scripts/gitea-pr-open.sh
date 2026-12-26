#!/bin/sh
# Commits the changes of the working tree to BRANCH, pushes it, and opens a Gitea pull request from
# BRANCH into BASE. When BRANCH already has an open pull request, its title and body are updated.
# Needs git and curl, plus jq. TOKEN can write the repository and its pull requests, API is
# https://HOST/api/v1/repos/OWNER/REPO.
# Exit 1: the lookup of the pull request failed (HTTP code on stderr). Exit 2: a missing argument.
set -eu

USAGE='usage: TOKEN=... API=... scripts/gitea-pr-open.sh BRANCH BASE TITLE BODY_FILE COMMIT_MESSAGE'
BRANCH=${1:?$USAGE}
BASE=${2:?$USAGE}
TITLE=${3:?$USAGE}
BODY_FILE=${4:?$USAGE}
COMMIT_MESSAGE=${5:?$USAGE}
: "${TOKEN:?$USAGE}" "${API:?$USAGE}"

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

git config user.name "security-bot"
git config user.email "security-bot@users.noreply.invalid"
git checkout -B "$BRANCH"
git add -A
git commit -m "$COMMIT_MESSAGE"
git push --force origin "$BRANCH"

code=$(curl -sS -o "$WORK/pr.json" -w '%{http_code}' -H "Authorization: token $TOKEN" "$API/pulls/$BASE/$BRANCH")
if [ "$code" != 200 ] && [ "$code" != 404 ]; then
  echo "gitea-pr-open.sh: could not look up the pull request (HTTP $code). Check the token." >&2
  exit 1
fi

number=
if [ "$code" = 200 ]; then
  number=$(jq -r 'select(.state == "open") | .number' "$WORK/pr.json")
fi

jq -n --rawfile body "$BODY_FILE" --arg head "$BRANCH" --arg base "$BASE" --arg title "$TITLE" \
  '{title: $title, body: $body, head: $head, base: $base}' > "$WORK/request.json"

method=POST
url="$API/pulls"
if [ -n "$number" ]; then
  method=PATCH
  url="$API/pulls/$number"
fi

curl -fsS -X "$method" -H "Authorization: token $TOKEN" -H "Content-Type: application/json" \
  -d @"$WORK/request.json" "$url" > /dev/null
