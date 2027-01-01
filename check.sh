#!/bin/sh
set -eu

observed_base=$(git -C policy rev-parse HEAD)
observed_head=$(git -C combined rev-parse HEAD)
test "$BASE" = "$observed_base"
test "$COMBINED" = "$observed_head"
test "$GITHUB_SHA" = "$observed_head"
test "$BASE" != "$COMBINED"
git -C combined merge-base --is-ancestor "$BASE" "$COMBINED"
printf 'event=%s base=%s combined=%s\n' "$GITHUB_EVENT_NAME" "$BASE" "$COMBINED"
git -C combined diff --name-status "$BASE" "$COMBINED"
case "$GITHUB_EVENT_NAME" in
  pull_request) exit 0 ;;
  merge_group)
    if git -C combined cat-file -e HEAD:reject-in-queue 2>/dev/null; then
      # Leave time for GitHub to build the following entry against this one.
      sleep 35
      printf '%s\n' 'Intentional failure of a disposable queue member' >&2
      exit 1
    fi
    ;;
  *) exit 2 ;;
esac
