#!/usr/bin/env bash
# Launch (plan 5.1): copy the Falcon media of dev into the prod media folder. Same server, run as root.
#
#   bin/falcon-db/launch-media.sh <prod-media-dir>          dry run: lists what would be added / replaced
#   bin/falcon-db/launch-media.sh <prod-media-dir> --go     copy
#
# Dev media is the media the new database points to: description pictures (wysiwyg/falcon-desc), the client's
# pages (wysiwyg/falcon-about, -wholesale, -shipping), filter swatches, category pictures, wheel_hubs.jpg, the
# PDP trust icons, the invoice logo (sales/store/logo, step 73)... ~600 MB in all, so the whole folder goes,
# not a hand-kept list. Product photos have the same paths on both sides.
# No --delete: prod files dev doesn't have stay. A prod file that dev replaces is kept in a backup folder
# (/root/falcon-media-replaced-<time>), so it can be put back. Files get the owner of <prod-media-dir>.
set -euo pipefail

SRC=/home/devfalcon/public_html/shared/pub/media/
DST=${1:?usage: launch-media.sh <prod-media-dir> [--go]}
DST=${DST%/}/
GO=${2:-}

[ "$(id -u)" = 0 ] || { echo "run as root (dev and prod are different accounts)"; exit 1; }
[ -d "$SRC" ] || { echo "no dev media: $SRC"; exit 1; }
[ -d "$DST" ] || { echo "no prod media folder: $DST"; exit 1; }
OWNER=$(stat -c %U "$DST")
GROUP=$(stat -c %G "$DST")

ARGS=(-a --itemize-changes --chown="$OWNER:$GROUP"
  --exclude=/catalog/product/cache/ --exclude=/tmp/ --exclude=/import/ --exclude=/captcha/
  --exclude=/analytics/ --exclude=/sitemap/ --exclude=/__MACOSX/ --exclude=/wysiwyg.tar
  --exclude='*.tar' --exclude='*.zip' --exclude='*.gz')

if [ "$GO" != "--go" ]; then
  echo ">> dry run: $SRC -> $DST (owner $OWNER:$GROUP)"
  rsync "${ARGS[@]}" --dry-run "$SRC" "$DST" | tee /tmp/falcon-media-dry-run.txt | tail -40
  echo ">> new files:      $(grep -c '^>f+++++++' /tmp/falcon-media-dry-run.txt || true)"
  echo ">> replaced files: $(grep -c '^>f[^+]' /tmp/falcon-media-dry-run.txt || true)  (full list: /tmp/falcon-media-dry-run.txt)"
  echo ">> run again with --go to copy"
  exit 0
fi

BACKUP=/root/falcon-media-replaced-$(date +%Y%m%d-%H%M)
rsync "${ARGS[@]}" --backup --backup-dir="$BACKUP" "$SRC" "$DST" > "$BACKUP.log"
echo ">> copied; log $BACKUP.log, replaced prod files in $BACKUP"
echo ">> next: bin/magento cache:flush on prod; LiteMage / Cloudflare purge"
