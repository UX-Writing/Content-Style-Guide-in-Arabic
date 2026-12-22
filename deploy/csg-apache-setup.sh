#!/usr/bin/env bash
# Apache settings for csg.uxwritingar.com that the site's own files can't carry.
# Run once as root on the server (Webmin > Tools > Terminal); see DEPLOY.md.
#
#   1. Makes the http -> https redirect permanent (301 instead of 302). Only
#      redirect rules in this site's own configuration are changed.
#   2. Shows the guide's own page (/404.html) for addresses that don't exist.
#
# Every changed file is backed up first. If Apache refuses the new settings, or
# the site stops answering, the backups are put back. Safe to run again.

set -euo pipefail

SITE="${CSG_HOST:-csg.uxwritingar.com}"
ROOT="${CSG_ROOT:-/home/uxwriting/domains/$SITE/public_html/public}"
CONF_DIRS="${CSG_CONF_DIRS:-/etc/apache2 /etc/httpd}"
HTACCESS="$ROOT/.htaccess"
STAMP="$(date +%F-%H%M%S)"
BACKUPS="${CSG_BACKUPS:-/root/csg-apache-backup-$STAMP}"

[ "$(id -u)" = 0 ] || { echo "شغّل الأمر بصلاحية root من Webmin." >&2; exit 1; }
[ -d "$ROOT" ] || { echo "لم أجد مجلد الموقع: $ROOT" >&2; exit 1; }

CTL="$(command -v apache2ctl || command -v apachectl || command -v httpd)"
changed=()

backup() { # backup <file>: keep a copy, with its owner and permissions
  mkdir -p "$BACKUPS$(dirname "$1")"
  cp -p "$1" "$BACKUPS$1"
  changed+=("$1")
}

restore() {
  local f
  for f in "${changed[@]}"; do cat "$BACKUPS$f" > "$f"; done
  "$CTL" -k graceful || true
  echo "أُعيدت الإعدادات السابقة، ولم يتغير شيء في الموقع." >&2
  exit 1
}

status() { curl -s -o /dev/null -m 20 -w '%{http_code}' "$@" || true; }

# Print a config file with this site's temporary https redirects made permanent.
# In a file with <VirtualHost> blocks, only blocks naming this site are changed.
permanent() {
  perl -0777 -e '
    my ($site, $file) = @ARGV;
    open my $fh, "<", $file or die "$file: $!";
    my $text = <$fh>;
    sub fix {
      my $t = shift;
      # Redirect / https://...   and   RedirectMatch ^/(.*)$ https://...
      $t =~ s{^([ \t]*Redirect(?:Match)?[ \t]+)(?:(?:302|temp)[ \t]+)?(?=[/^"(]\S*[ \t]+"?https://)}{${1}301 }gmi;
      # RewriteRule ... https://... [R,L]   (R alone means 302)
      $t =~ s{^([ \t]*RewriteRule[ \t]+\S+[ \t]+"?https://\S+[ \t]+\[(?:[^\]\n]*,)?)(?:R|redirect)(?:=(?:302|temp))?(?=[,\]])}{${1}R=301}gmi;
      return $t;
    }
    if ($text =~ /<VirtualHost/i) {
      $text =~ s{(<VirtualHost\b.*?</VirtualHost>)}{
        my $b = $1;
        $b =~ /^[ \t]*ServerName[ \t]+"?(?:https?:\/\/)?\Q$site\E(?::\d+)?"?[ \t]*$/mi ? fix($b) : $b
      }gsie;
    } else {
      $text = fix($text);
    }
    print $text;
  ' "$SITE" "$1"
}

before="$(status "http://$SITE/")"

# 1. The redirect: this site's virtual host, or .htaccess in the site folders
mapfile -t files < <(
  for d in $CONF_DIRS; do
    [ -d "$d" ] && grep -RIlFi -- "$SITE" "$d" 2>/dev/null
  done | xargs -r -d '\n' readlink -f | sort -u | grep -E '\.conf$|/[^./]+$' || true
)
for f in "$HTACCESS" "$(dirname "$ROOT")/.htaccess"; do
  [ -f "$f" ] && files+=("$f")
done

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
for f in "${files[@]}"; do
  permanent "$f" > "$tmp"
  if ! cmp -s "$tmp" "$f"; then
    backup "$f"
    cat "$tmp" > "$f" # keeps the file's owner, permissions and links
    echo "عُدّل التحويل في: $f"
  fi
done

# 2. The 404 page
if [ -f "$ROOT/404.html" ]; then
  if ! grep -q '^# BEGIN csg-404' "$HTACCESS" 2>/dev/null; then
    if [ ! -e "$HTACCESS" ]; then
      touch "$HTACCESS"
      chown --reference="$ROOT" "$HTACCESS"
    fi
    case " ${changed[*]:-} " in *" $HTACCESS "*) ;; *) backup "$HTACCESS" ;; esac
    [ -z "$(tail -c1 "$HTACCESS")" ] || echo >> "$HTACCESS"
    printf '%s\n' '# BEGIN csg-404' 'ErrorDocument 404 /404.html' '# END csg-404' >> "$HTACCESS"
    echo "أُضيفت صفحة 404 إلى: $HTACCESS"
  fi
else
  echo "لم تُنشر صفحة 404 بعد. انتظر 7 دقائق من دمج التعديل، ثم شغّل الأمر مرة أخرى." >&2
fi

if [ "${#changed[@]}" -gt 0 ]; then
  "$CTL" -t || restore
  "$CTL" -k graceful || restore
  sleep 2
  [ "$(status "https://$SITE/")" = 200 ] || restore
  echo "النسخ الاحتياطية في: $BACKUPS"
fi

# Result
redirect="$(status "http://$SITE/")"
missing="$(curl -s -m 20 "https://$SITE/csg-404-check/" || true)"
echo
if [ "$redirect" = 301 ]; then
  echo "✅ التحويل من http إلى https دائم (301)"
else
  echo "❌ التحويل ما زال $redirect (كان $before). أرسل الأسطر التالية إلى Claude:"
  for f in "${files[@]}"; do grep -HniE '^[[:space:]]*(Redirect|Rewrite)' "$f" || true; done
fi
case "$missing" in
  *csg-not-found*) echo "✅ صفحة 404 تظهر بتصميم الدليل" ;;
  *) echo "❌ صفحة 404 لا تظهر بتصميم الدليل بعد" ;;
esac
