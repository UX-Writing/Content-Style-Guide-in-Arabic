#!/usr/bin/env bash
# Stop changes that the Claude plugin directory refuses in an update:
#   - a changed, added or removed image (the icon must stay as it is in the live version)
#   - code blocks in the plugin's text
#   - web addresses that the live version doesn't have
# After the directory accepts a new icon, update ICON_SHA256 below.
set -euo pipefail

cd "$(dirname "$0")/.."

PLUGIN="plugins/uxwritingar-style-guide"
ICON="$PLUGIN/.claude-plugin/icon.png"
ICON_SHA256="6c0ab6f00c5cc4d8271dda0b572f43bbbd485ffe09d634571578529df5307771"
KNOWN_URLS="https://csg.uxwritingar.com
https://github.com/UX-Writing/Content-Style-Guide-in-Arabic
https://github.com/quinnkeast/product-language-framework"

failed=0
fail() { echo "::error::$1"; failed=1; }

if [ "$(sha256sum "$ICON" 2>/dev/null | cut -d' ' -f1)" != "$ICON_SHA256" ]; then
  fail "The plugin icon differs from the live version. The directory refuses changed images."
fi

images="$(find "$PLUGIN" -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.gif' -o -iname '*.webp' -o -iname '*.svg' \) ! -path "$ICON")"
[ -z "$images" ] || fail "Images other than the icon: $images"

if grep -rnIE '^[[:space:]>]*(```|~~~)' "$PLUGIN"; then
  fail "Code blocks in the plugin's text. Use a quote (>) instead."
fi

new_urls="$(grep -rhoIE 'https?://[^] )>"]+' "$PLUGIN" | sort -u | grep -vxF "$KNOWN_URLS" || true)"
[ -z "$new_urls" ] || fail "New web addresses: $new_urls"

[ "$failed" -eq 0 ] && echo "The plugin follows the directory's update rules."
exit "$failed"
