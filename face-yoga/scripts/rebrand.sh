#!/bin/bash
# Fills in Config/App.xcconfig, the one setup file, and keeps the AccentColor asset in step.
#   scripts/rebrand.sh --name "Your App" --bundle com.you.yourapp [--accent "#RRGGBB"] [--accent-dark "#RRGGBB"]
#                      [--team ABCDE12345] [--email you@yourapp.com] [--terms yourapp.com/terms] [--privacy yourapp.com/privacy]
# You can also edit Config/App.xcconfig by hand; this script only saves typing.
set -euo pipefail
cd "$(dirname "$0")/.."
config=Config/App.xcconfig

set_value() {
  # Replaces "KEY = anything" with "KEY = value" in the xcconfig.
  local key="$1" value="$2"
  grep -q "^${key} =" "$config" || { echo "Missing ${key} in ${config}" >&2; exit 1; }
  # "&", "|" and "\" mean something to sed; in a name they are only letters.
  local safe; safe=$(printf '%s' "$value" | sed 's/[&|\\]/\\&/g')
  sed -i '' "s|^${key} =.*|${key} = ${safe}|" "$config"
  echo "${key} = ${value}"
}

hex() {
  local h=${1#\#}
  [[ "$h" =~ ^[0-9A-Fa-f]{6}$ ]] || { echo "Colors look like #1F6F5F" >&2; exit 1; }
  echo "$h" | tr '[:lower:]' '[:upper:]'
}

set_asset() {
  # The AccentColor asset tints system UI (alerts, some controls) before the app's own theme
  # applies. Index 0 is the light colour, 1 the dark one.
  python3 - Sources/Resources/Assets.xcassets/AccentColor.colorset/Contents.json "$1" "$2" <<'PY'
import json, sys
path, index, hexv = sys.argv[1], int(sys.argv[2]), sys.argv[3]
data = json.load(open(path))
c = data["colors"][index]["color"]["components"]
c["red"], c["green"], c["blue"] = "0x" + hexv[0:2], "0x" + hexv[2:4], "0x" + hexv[4:6]
json.dump(data, open(path, "w"), indent=2)
PY
}

[[ $# -eq 0 ]] && { sed -n '2,5p' "$0"; exit 1; }
while [[ $# -gt 0 ]]; do
  case "$1" in
    --name) set_value APP_DISPLAY_NAME "$2"; shift 2 ;;
    --bundle)
      [[ "$2" =~ ^[A-Za-z0-9.-]+$ ]] || { echo "Bundle id may only use letters, digits, dots and dashes" >&2; exit 1; }
      set_value APP_BUNDLE_ID "$2"; shift 2 ;;
    --team) set_value APP_TEAM_ID "$2"; shift 2 ;;
    --email) set_value SUPPORT_EMAIL "$2"; shift 2 ;;
    --terms) set_value TERMS_URL "${2#https://}"; shift 2 ;;
    --privacy) set_value PRIVACY_URL "${2#https://}"; shift 2 ;;
    --accent-dark) value=$(hex "$2"); set_value ACCENT_DARK "$value"; set_asset 1 "$value"; shift 2 ;;
    --accent) value=$(hex "$2"); set_value ACCENT_LIGHT "$value"; set_asset 0 "$value"; shift 2 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done
