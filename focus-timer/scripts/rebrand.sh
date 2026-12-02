#!/bin/bash
# Renames the app on the home screen, changes the bundle id and the accent color.
#   scripts/rebrand.sh --name "Your App" --bundle com.you.yourapp [--accent "#RRGGBB"]
# The Xcode target keeps its template name; rename it in Xcode (click the project name) if you like.
set -euo pipefail
cd "$(dirname "$0")/.."

name="" bundle="" accent=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --name) name="$2"; shift 2 ;;
    --bundle) bundle="$2"; shift 2 ;;
    --accent) accent="$2"; shift 2 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done
[[ -z "$name" && -z "$bundle" && -z "$accent" ]] && { echo "Pass --name, --bundle and/or --accent" >&2; exit 1; }

project=$(ls -d *.xcodeproj | head -1)

if [[ -n "$name" ]]; then
  sed -i '' "s/^APP_DISPLAY_NAME = .*/APP_DISPLAY_NAME = ${name}/" Config/App.xcconfig
  echo "Display name: $name"
fi

if [[ -n "$bundle" ]]; then
  [[ "$bundle" =~ ^[A-Za-z0-9.-]+$ ]] || { echo "Bundle id may only use letters, digits, dots and dashes" >&2; exit 1; }
  sed -i '' -E "s/PRODUCT_BUNDLE_IDENTIFIER: .*/PRODUCT_BUNDLE_IDENTIFIER: ${bundle}/" project.yml
  sed -i '' -E "s/PRODUCT_BUNDLE_IDENTIFIER = [^;]*;/PRODUCT_BUNDLE_IDENTIFIER = ${bundle};/" "$project/project.pbxproj"
  echo "Bundle id: $bundle"
fi

if [[ -n "$accent" ]]; then
  hex=${accent#\#}
  [[ "$hex" =~ ^[0-9A-Fa-f]{6}$ ]] || { echo "Accent must look like #1F6F5F" >&2; exit 1; }
  hex=$(echo "$hex" | tr '[:lower:]' '[:upper:]')
  # Light value of Theme.accent; the dark value is left for you to tune (lighter, less saturated).
  sed -i '' -E "s/(static let accent = Color\(light: 0x)[0-9A-Fa-f]{6}/\1${hex}/" Sources/Theme/Theme.swift
  colorset=Sources/Resources/Assets.xcassets/AccentColor.colorset/Contents.json
  python3 - "$colorset" "$hex" <<'PY'
import json, sys
path, hexv = sys.argv[1], sys.argv[2]
data = json.load(open(path))
light = data["colors"][0]["color"]["components"]
light["red"], light["green"], light["blue"] = "0x" + hexv[0:2], "0x" + hexv[2:4], "0x" + hexv[4:6]
json.dump(data, open(path, "w"), indent=2)
PY
  echo "Accent: #$hex (tune the dark value in Sources/Theme/Theme.swift)"
fi
