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
SITE="https://csg.uxwritingar.com"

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
    printf 'source: %s/%s/\n' "$SITE" "$slug"
    printf -- '---\n\n'
    printf '<!-- Generated from %s by scripts/sync-plugin-references.sh. Do not edit by hand. -->\n\n' "$page"
    # Drop the TOML front matter (between the first two +++ lines), then
    # turn site-relative links into full links to the published guide.
    awk 'BEGIN { fm = 0 } /^\+\+\+[[:space:]]*$/ && fm < 2 { fm++; next } fm >= 2 { print }' "$page" \
      | sed '/./,$!d' \
      | sed "s#](/#](${SITE}/#g"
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
