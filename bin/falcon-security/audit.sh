#!/bin/bash
# Falcon prod security audit (plan 2.9). READ-ONLY: changes nothing on the server.
# Run from the Mac by the user (auto mode does not touch falcon_prod):
#   ssh falcon_prod 'bash -s' < bin/falcon-security/audit.sh > ~/Desktop/falcon-audit.txt 2>&1
set -u
W=$(readlink -f ~/www)          # ~/www -> public_html (releases/ shared/ current)
M=$W/shared/pub/media
L=~/access-logs
h() { printf '\n=== %s\n' "$*"; }

h "0. versions"
cd "$W/current" && php bin/magento --version 2>/dev/null; php -v | head -1; readlink -f "$W/current"

h "1. php-like files under media, by directory"
find "$M" -xdev -type f -iregex '.*\.\(php[0-9]*\|phtml\|pht\|phar\|phps\|pl\|py\|cgi\|sh\)$' -printf '%h\n' \
  | sed "s|^$M/||" | sort | uniq -c | sort -rn | head -20
h "1b. custom_options: total files, newest 5, .htaccess"
find "$M/custom_options" -type f | wc -l
find "$M/custom_options" -type f -printf '%TY-%Tm-%Td %TH:%TM %6s %p\n' | sort | tail -5
cat "$M/custom_options/.htaccess" 2>&1 | head -8
h "1c. one sample upload (first 300 bytes, non-printable escaped)"
f=$(find "$M/custom_options" -type f -iname '*.ph*' | head -1); echo "$f"; [ -n "$f" ] && head -c 300 "$f" | cat -v; echo
h "1d. php handling rules (media/.htaccess, docroot .htaccess)"
grep -n 'FilesMatch\|php_flag\|AddHandler\|SetHandler\|Require' "$M/.htaccess"
grep -n 'AddHandler\|AddType\|SetHandler' "$W/.htaccess" "$W/current/pub/.htaccess" 2>/dev/null | head

h "2. web requests to media/custom_options or php in media: status codes"
ls -la "$L"/ 2>&1 | head
grep -hE 'GET /media/(custom_options|[^ ]*\.ph)' "$L"/* 2>/dev/null | awk '{print $9}' | sort | uniq -c
h "2b. ...of them answered 200 (last 20)"
grep -hE 'GET /media/(custom_options|[^ ]*\.ph)' "$L"/* 2>/dev/null | awk '$9==200' | tail -20
h "2c. POSTs to REST carts (upload path) by IP, top 10"
grep -hE '"POST /rest/[^ ]*carts/' "$L"/* 2>/dev/null | awk '{print $1}' | sort | uniq -c | sort -rn | head
h "2d. archived logs"
ls -la ~/logs 2>/dev/null | tail -5

h "3. crontab"
crontab -l 2>&1

h "4. files in the live release newer than its composer.lock (no generated/static/var/media)"
cd "$W/current/" && find . -xdev -type f -newer composer.lock -not -path './generated/*' -not -path './pub/static/*' \
  -not -path './var/*' -not -path './pub/media/*' 2>/dev/null | head -30
h "4b. php files in ~ outside releases/media/wp/vendor, changed in the last 120 days"
find ~ -xdev -type f -iname '*.ph*' -mtime -120 -not -path "$W/releases/*" -not -path "$M/*" -not -path "$W/shared/pub/wp/*" \
  -not -path '*/vendor/*' -not -path "$HOME/.cache/*" -not -path "$HOME/.composer/*" -not -path "$HOME/.cpanel/*" 2>/dev/null | head -40

h "5. WordPress (FishPig): php in uploads, recently changed php, version, plugins"
WP=$W/shared/pub/wp
find "$WP/wp-content/uploads" -type f -iname '*.ph*' 2>/dev/null | head
find "$WP" -type f -name '*.php' -mtime -60 -not -path '*/cache/*' 2>/dev/null | head -30
grep -m1 '^\$wp_version' "$WP/wp-includes/version.php" 2>/dev/null
ls "$WP/wp-content/plugins" 2>/dev/null

h "6. admin users, integrations, live API tokens"
cd "$W/current" && php -r '
$c = (include "app/etc/env.php")["db"]["connection"]["default"];
$p = new PDO("mysql:host={$c["host"]};dbname={$c["dbname"]}", $c["username"], $c["password"]);
foreach ([
  "SELECT user_id, username, email, is_active, created, logdate FROM admin_user",
  "SELECT integration_id, name, email, status, setup_type, updated_at FROM integration",
  "SELECT COUNT(*) n, MAX(created_at) last FROM oauth_token WHERE revoked = 0",
] as $q) {
  echo "-- $q\n";
  foreach ($p->query($q, PDO::FETCH_ASSOC) as $r) echo implode("\t", array_map("strval", $r)), "\n";
}'
echo; echo "audit done"
