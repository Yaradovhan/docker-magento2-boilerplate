#!/bin/bash
# Falcon prod (plan 2.9): stop scripts in media from running or being served. Run by the user AFTER audit.sh:
#   ssh falcon_prod 'bash -s' < bin/falcon-security/harden-media.sh
# 1) shows whether a harmless test script in media EXECUTES today (.php / .php8 / .phar) - tells if the uploads were live
# 2) moves every script-like file out of media into ~/quarantine-YYYYMMDD/media-php.tgz (kept as evidence, chmod 600)
# 3) appends a deny rule to shared/pub/media/.htaccess (backup next to it), ensures custom_options/.htaccess denies all
# 4) repeats the test: every probe must now answer 403
set -eu
W=$(readlink -f ~/www)
M=$W/shared/pub/media
URL=${URL:-https://falconbrakes.com/media}
STAMP=$(date +%Y%m%d-%H%M%S)
Q=~/quarantine-${STAMP%-*}
EXT='php php8 phar'

probe() {   # media root (FilesMatch rule) and custom_options/quote (where the uploads land)
  for d in . custom_options/quote; do
    for e in $EXT; do
      f="$d/zz-probe-$STAMP.$e"
      printf '<?php echo "EXEC-" . (40 + 2);\n' > "$M/$f"
      code=$(curl -s -o /tmp/zz-probe-$$ -w '%{http_code}' "$URL/$f" || true)
      body=$(head -c 40 /tmp/zz-probe-$$ | tr -d '\n'); rm -f /tmp/zz-probe-$$ "$M/$f"
      case "$body" in *EXEC-42*) v='EXECUTES';; *'<?php'*) v='served as source';; *) v='blocked';; esac
      printf '  %-28s HTTP %s  %s\n' "$f" "$code" "$v"
    done
  done
}

echo "== 1. before"; probe

echo "== 2. quarantine -> $Q/media-php.tgz"
mkdir -p "$Q"; chmod 700 "$Q"
cd "$M"
n=$(find . -xdev -type f -iregex '.*\.\(php[0-9]*\|phtml\|pht\|phar\|phps\|cgi\|pl\|py\|sh\)$' | wc -l)
if [ "$n" -gt 0 ]; then
  find . -xdev -type f -iregex '.*\.\(php[0-9]*\|phtml\|pht\|phar\|phps\|cgi\|pl\|py\|sh\)$' -print0 \
    | tar --null -czf "$Q/media-php-$STAMP.tgz" --remove-files -T -
  chmod 600 "$Q/media-php-$STAMP.tgz"
fi
echo "  moved $n files; left in media: $(find . -xdev -type f -iregex '.*\.\(php[0-9]*\|phtml\|pht\|phar\)$' | wc -l)"

echo "== 3. .htaccess"
if ! grep -q 'falcon-2.9' "$M/.htaccess"; then
  cp -p "$M/.htaccess" "$M/.htaccess.bak-$STAMP"
  cat >> "$M/.htaccess" <<'EOF'

# falcon-2.9: media never runs or serves scripts (uploads via custom options land here)
<FilesMatch "(?i)\.(ph(p[0-9]*|t|tml|ar|ps)|cgi|pl|py|sh)$">
    Require all denied
</FilesMatch>
EOF
  echo "  rule added (backup .htaccess.bak-$STAMP)"
else
  echo "  rule already present"
fi
if [ -d "$M/custom_options" ] && ! grep -q 'Require all denied' "$M/custom_options/.htaccess" 2>/dev/null; then
  [ -f "$M/custom_options/.htaccess" ] && cp -p "$M/custom_options/.htaccess" "$M/custom_options/.htaccess.bak-$STAMP"
  printf '<IfVersion < 2.4>\n    order deny,allow\n    deny from all\n</IfVersion>\n<IfVersion >= 2.4>\n    Require all denied\n</IfVersion>\n' \
    > "$M/custom_options/.htaccess"
  echo "  custom_options/.htaccess set to deny all"
fi

echo "== 4. after (all must be 403 / blocked)"; probe
img=$(cd "$M" && find catalog/product -maxdepth 3 -type f -name '*.jpg' 2>/dev/null | head -1)
echo "== media still serves images ($img): HTTP $(curl -s -o /dev/null -w '%{http_code}' "$URL/$img")"
