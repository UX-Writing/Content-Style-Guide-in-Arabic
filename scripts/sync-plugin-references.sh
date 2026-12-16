#!/usr/bin/env bash
# Copy the guide pages from content/docs/ into the Claude plugin's skill as
# reference files, so the plugin carries the full guide inside its own folder
# (the plugin directory only installs the plugin folder).
#
# Run it after editing any page in content/docs/:
#   ./scripts/sync-plugin-references.sh
# Run with --check to fail when the references are out of date (used in CI).
set -euo pipefail

cd "$(dirname "$0")/.."

SRC="content/docs"
DEST="plugins/uxwritingar-style-guide/skills/arabic-ux-writing/references"
# Sections left out of the plugin copy: they only hold download and install
# steps for the guide, which the plugin directory refuses.
DROP_SECTIONS="## استخدام الدليل مع الوكلاء الرقميين|### تحميل الدليل"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

for page in "$SRC"/*.md; do
  name="$(basename "$page")"
  [ "$name" = "_index.md" ] && continue

  title="$(sed -n 's/^title *= *"\(.*\)"$/\1/p' "$page" | head -n 1)"
  slug="$(sed -n 's/^slug *= *"\(.*\)"$/\1/p' "$page" | head -n 1)"
  [ -n "$slug" ] || slug="${name%.md}"

  {
    printf -- '---\n'
    printf 'title: "%s"\n' "$title"
    printf -- '---\n\n'
    printf '<!-- Generated from the guide page %s. Do not edit by hand. -->\n\n' "$slug"
    # Drop the TOML front matter (between the first two +++ lines) and the
    # sections in DROP_SECTIONS. Then keep the text of each link and drop its address,
    # drop bare web addresses, and turn the HTML links in the examples into
    # underlined text: the plugin directory refuses commands and
    # web addresses in a plugin's files.
    awk -v drop="$DROP_SECTIONS" '
      BEGIN { fm = 0; skip = 0; n = split(drop, d, "|"); for (i = 1; i <= n; i++) dropped[d[i]] = 1 }
      /^\+\+\+[[:space:]]*$/ && fm < 2 { fm++; next }
      fm < 2 { next }
      /^##+ / { skip = ($0 in dropped) }
      !skip { print }
    ' "$page" \
      | sed '/./,$!d' \
      | sed -E 's#\[([^]]*)\]\([^)]*\)#\1#g; s#<?https?://[^ )>]*>?##g' \
      | sed -E 's#<a [^>]*>([^<]*)</a>#<u>\1</u>#g'
  } > "$tmp/$slug.md"
done

if [ "${1:-}" = "--check" ]; then
  if ! diff -r -q "$tmp" "$DEST" > /dev/null 2>&1; then
    diff -r "$tmp" "$DEST" | head -n 40 || true
    echo "::error::The plugin references are out of date. Run ./scripts/sync-plugin-references.sh and commit the result."
    exit 1
  fi
  echo "Plugin references are up to date."
  exit 0
fi

rm -rf "$DEST"
mkdir -p "$DEST"
cp "$tmp"/*.md "$DEST"/
echo "Synced $(ls "$DEST" | wc -l) pages into $DEST"
