#!/bin/bash
# Fails when the Art enum and the imagesets in Assets.xcassets/Art disagree.
set -euo pipefail
cd "$(dirname "$0")/.."
cases=$(grep -o 'case [A-Za-z0-9]* = "[^"]*"' Sources/Shared/Art.swift | sed 's/.*"\(.*\)"/\1/' | sort)
sets=$(ls Sources/Resources/Assets.xcassets/Art | grep '\.imageset$' | sed 's/\.imageset$//' | sort)
if [ "$cases" != "$sets" ]; then
  echo "Art enum and imagesets differ:"
  diff <(echo "$cases") <(echo "$sets") || true
  exit 1
fi
echo "Art check passed ($(echo "$sets" | wc -l | tr -d ' ') images)"
