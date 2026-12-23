#!/bin/zsh
# Renders every film over photos on the Mac, no simulator needed, and builds one contact sheet
# per photo with ImageMagick if it is installed.
#   scripts/film-sheet.sh <out-dir> photo1.png photo2.jpg ...
set -euo pipefail
cd "$(dirname "$0")/.."
out=${1:?usage: scripts/film-sheet.sh <out-dir> <photo>...}; shift
bin=$(mktemp -d)/film-sheet
swiftc -O -swift-version 6 -o "$bin" Sources/Film/*.swift scripts/film-sheet/main.swift 2>&1 \
  | grep -v "^$" || true
[[ -x "$bin" ]] || { echo "build failed"; exit 1; }
"$bin" "$out" "$@"
if command -v magick >/dev/null; then
  for photo in "$@"; do
    stem=${${photo:t}:r}
    magick montage "$out/${stem}__"*.jpg -resize 260x -tile 7x -geometry +4+4 -background "#111" "$out/sheet-$stem.jpg" 2>/dev/null || true
  done
fi
