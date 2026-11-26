#!/usr/bin/env bash
# Falcon DB build: CDR catalog + Falcon identity and prices.
#
#   bin/falcon-db/build.sh import <cdr-dump.sql.gz>   recreate $DB from a CDR mysqldump (filtered)
#   bin/falcon-db/build.sh ref <ssh-host>             load Falcon reference data (prices, URLs) into $REF_DB
#                                                     from a Falcon server, read-only (falcon_dev / falcon_prod)
#   bin/falcon-db/build.sh data <ssh-host>            load Falcon's own orders/customers/subscribers into $REF_DB (read-only export)
#   bin/falcon-db/build.sh apply <local|dev|prod> [step]
#                                                     run sql/10..90 on $DB (only steps starting with [step], e.g. 90)
#   bin/falcon-db/build.sh push <ssh-host> <db>       stream $DB into an EXISTING EMPTY database on a server: no derived
#                                                     index data (the reindex rebuilds it), no triggers; refuses if the
#                                                     server disk would pass MAX_DISK_PCT (93). DRY_RUN=1: checks only
#   bin/falcon-db/build.sh analyze                    fix index statistics (also run by import and apply;
#                                                     without it the category reindex hangs on CDR data)
#   bin/falcon-db/build.sh check <local|dev|prod> [all|N]
#                                                     HTTP check of the old Falcon URLs (step 50): every 'Falcon 301'
#                                                     + N random per type (default 300), or all 282k; 301 -> 200, no chains
#
# Env: DB (falcon_cdr), REF_DB (falcon_ref), FALCON_EMAIL, MYSQL / MYSQLDUMP (client commands, default: local docker;
#      MYSQL="ssh falcon_dev mysql" DB=devfalcon_cdr runs apply / analyze on the dev server).
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
DB="${DB:-falcon_cdr}"
REF_DB="${REF_DB:-falcon_ref}"
MYSQL="${MYSQL:-docker exec -i falcon_mariadb mysql -uroot -proot}"
MYSQLDUMP="${MYSQLDUMP:-docker exec -i falcon_mariadb mysqldump -uroot -proot}"
FALCON_EMAIL="${FALCON_EMAIL:-info@falconbrakes.com}"   # TODO: real Falcon address from the client

mysql_run() { $MYSQL "$@"; }

cmd_import() {
    local dump="$1"
    [ -f "$dump" ] || { echo "dump not found: $dump" >&2; exit 1; }
    echo ">> recreate $DB"
    echo "DROP DATABASE IF EXISTS \`$DB\`; CREATE DATABASE \`$DB\` CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci;" | mysql_run
    echo ">> import (filtered) $dump"
    gzip -dc "$dump" | python3 -I "$HERE/cdr-dump-filter.py" | mysql_run --max_allowed_packet=1G "$DB"
    cmd_analyze
    echo ">> done"
}

# InnoDB's default 20-page sample gives nonsense index statistics on the big, skewed EAV
# tables right after a bulk import (catalog_product_entity_int: 1,914 distinct store_ids
# instead of 2). The optimizer then picks a store_id scan per child product and the
# catalog_category_product reindex hangs for hours (2026-11-24: 10 h on one batch).
# Pin a larger sample on every big table (instant; kept in the table definition and in
# dumps, so no server-wide setting is needed) and recompute statistics for all tables.
cmd_analyze() {
    local t
    echo ">> stats sample pages on tables over 500k rows"
    for t in $(echo "SELECT table_name FROM information_schema.tables WHERE table_schema='$DB'
                     AND engine='InnoDB' AND table_type='BASE TABLE' AND table_rows > 500000" | mysql_run -N); do
        echo "ALTER TABLE \`$t\` STATS_SAMPLE_PAGES=4000, ALGORITHM=INSTANT;" | mysql_run "$DB"
    done
    echo ">> analyze all tables in $DB"
    echo "SELECT CONCAT('ANALYZE TABLE \`', table_name, '\`;') FROM information_schema.tables
          WHERE table_schema='$DB' AND table_type='BASE TABLE'" \
        | mysql_run -N | mysql_run -N "$DB" | grep -vE '[[:space:]]status[[:space:]]+OK$' || true
}

cmd_ref() {
    local host="$1" tmp
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' RETURN
    echo ">> export from $host (read-only)"
    ssh "$host" 'cd ~/www/current && php' < "$HERE/export-falcon-ref.php" > "$tmp/ref.tsv"
    grep -q '^##END' "$tmp/ref.tsv" || { echo "export incomplete" >&2; exit 1; }
    awk -v d="$tmp" '/^##END/{exit} /^##TABLE/{f=d"/"$2".tsv"; next} {print > f}' "$tmp/ref.tsv"
    {
        echo "CREATE DATABASE IF NOT EXISTS \`$REF_DB\` CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci; USE \`$REF_DB\`;"
        cat <<'SQL'
DROP TABLE IF EXISTS products, categories, url_rewrite, catalogrule;
CREATE TABLE products (entity_id INT PRIMARY KEY, sku VARCHAR(64), type_id VARCHAR(32), price DECIMAL(20,6), special_price DECIMAL(20,6),
  special_from DATETIME, special_to DATETIME, status INT, visibility INT, url_key VARCHAR(255), name VARCHAR(255), KEY (sku));
CREATE TABLE categories (entity_id INT PRIMARY KEY, parent_id INT, path VARCHAR(255), level INT, name VARCHAR(255), url_key VARCHAR(255),
  url_path VARCHAR(255), is_active INT, KEY (parent_id), KEY (url_path));
CREATE TABLE url_rewrite (url_rewrite_id INT PRIMARY KEY, entity_type VARCHAR(32), entity_id INT, request_path VARCHAR(255),
  target_path VARCHAR(255), redirect_type INT, store_id INT, metadata TEXT, KEY (entity_type, entity_id), KEY (request_path));
CREATE TABLE catalogrule (rule_id INT PRIMARY KEY, name VARCHAR(255), is_active INT, simple_action VARCHAR(32), discount_amount DECIMAL(20,6),
  from_date DATE, to_date DATE, stop_rules_processing INT, sort_order INT, conditions_serialized MEDIUMTEXT);
SQL
    } | mysql_run
    # with the docker client the TSV files must be inside the container
    local c
    c="$(echo "$MYSQL" | sed -n 's/.*exec -i \([^ ]*\) .*/\1/p')"
    for t in products categories url_rewrite catalogrule; do
        if [ -n "$c" ]; then
            docker cp "$tmp/$t.tsv" "$c:/tmp/ref_$t.tsv" >/dev/null
            echo "LOAD DATA LOCAL INFILE '/tmp/ref_$t.tsv' INTO TABLE $t;" | mysql_run --local-infile=1 "$REF_DB"
        else
            mysql_run --local-infile=1 "$REF_DB" -e "LOAD DATA LOCAL INFILE '$tmp/$t.tsv' INTO TABLE $t;"
        fi
    done
    echo "SELECT 'products', COUNT(*) FROM products UNION ALL SELECT 'categories', COUNT(*) FROM categories
          UNION ALL SELECT 'url_rewrite', COUNT(*) FROM url_rewrite UNION ALL SELECT 'catalogrule', COUNT(*) FROM catalogrule;" | mysql_run -t "$REF_DB"
}

cmd_data() {
    local host="$1" tmp
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' RETURN
    echo ">> export Falcon own data from $host (read-only)"
    ssh "$host" 'cd ~/www/current && php' < "$HERE/export-falcon-data.php" > "$tmp/data.sql"
    grep -q '^SET FOREIGN_KEY_CHECKS = 1;' "$tmp/data.sql" || { echo "export incomplete" >&2; exit 1; }
    echo "CREATE DATABASE IF NOT EXISTS \`$REF_DB\` CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci;" | mysql_run
    mysql_run "$REF_DB" < "$tmp/data.sql"
    echo ">> loaded into $REF_DB"
}

# sets the caller's base / engine / prefix / host for an environment
env_vars() {
    case "$1" in
        local) base='https://falcon.m2.loc/';       engine='opensearch';     prefix='falcon_cdr_local'; host='opensearch' ;;
        dev)   base='https://falcon.magelab.dev/';  engine='elasticsearch7'; prefix='falcon_dev';       host='localhost' ;;
        prod)  base='https://falconbrakes.com/';    engine='elasticsearch7'; prefix='falcon_prod';      host='localhost' ;;
        *) echo "unknown env: $1" >&2; exit 1 ;;
    esac
}

cmd_apply() {
    local env="$1" only="${2:-}" base engine prefix host f
    env_vars "$env"
    for f in "$HERE"/sql/[0-9]*.sql; do
        case "$(basename "$f")" in "$only"*) ;; *) continue ;; esac
        echo ">> $(basename "$f")"
        {
            printf "SET @falcon_email = '%s', @base_url = '%s', @search_engine = '%s', @search_prefix = '%s', @search_host = '%s';\n" \
                "$FALCON_EMAIL" "$base" "$engine" "$prefix" "$host"
            cat "$f"
        } | mysql_run -t "$DB"
    done
    cmd_analyze
    echo ">> applied for $env"
}

# Index and changelog tables that the full reindex rebuilds: only their structure goes to a server
# (~9 of 22 GB on 2026-11-24 — the dev server shares its disk with CDR prod).
DERIVED_RE='(_cl|_replica|_tmp|_idx)$|_index|^catalogrule_(product|group_website)|^cataloginventory_stock_status|_flat_'

cmd_push() {
    local host="$1" target="$2" need total used now after t state
    local -a skip=()
    case "$target" in crossdrilled*|devcdr*|cdr*) echo "✗ $target looks like a CDR database" >&2; exit 1 ;; esac

    # the whole local size, derived tables included: the reindex on the server brings them back
    need="$(echo "SELECT SUM(data_length + index_length) FROM information_schema.tables WHERE table_schema = '$DB'" | mysql_run -N)"
    read -r total used <<<"$(ssh "$host" 'df -B1 --output=size,used ~ | tail -1')"
    now=$(( used * 100 / total )); after=$(( (used + need) * 100 / total ))
    echo ">> $host disk: ${now}% now, ~${after}% after import + reindex (+$(( need / 1024 / 1024 / 1024 )) GB)"
    if [ "$after" -ge "${MAX_DISK_PCT:-93}" ]; then
        echo "✗ over ${MAX_DISK_PCT:-93}%: the server's Elasticsearch (shared with CDR prod) makes every index read-only at 95%" >&2
        exit 1
    fi

    # the target must exist (cPanel: uapi Mysql create_database) and be empty
    state="$(ssh "$host" "mysql -N -e \"SELECT (SELECT COUNT(*) FROM information_schema.schemata WHERE schema_name = '$target'),
                                               (SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = '$target')\"" 2>/dev/null)"
    case "$state" in
        1*0) ;;
        1*) echo "✗ $host:$target is not empty" >&2; exit 1 ;;
        *)  echo "✗ $host:$target does not exist (or no privileges on it)" >&2; exit 1 ;;
    esac

    while read -r t; do skip+=("--ignore-table-data=$DB.$t"); done < <(
        echo "SELECT table_name FROM information_schema.tables WHERE table_schema = '$DB' AND table_type = 'BASE TABLE'
              AND table_name REGEXP '$DERIVED_RE'" | mysql_run -N)
    echo ">> $DB -> $host:$target: ${#skip[@]} derived tables as structure only, no triggers, DEFINERs stripped"
    if [ -n "${DRY_RUN:-}" ]; then echo ">> DRY_RUN: nothing sent"; return; fi

    # Triggers (mview, DEFINER = the local user) are recreated on the server by indexer:set-mode schedule;
    # the view's DEFINER becomes the importing cPanel user (no SUPER there).
    $MYSQLDUMP --single-transaction --quick --no-tablespaces --skip-triggers --hex-blob --max_allowed_packet=1G \
            "${skip[@]}" "$DB" \
        | LC_ALL=C sed -E 's/DEFINER=`[^`]+`@`[^`]+`//' \
        | gzip -1 \
        | ssh "$host" "gunzip | mysql --max_allowed_packet=1G '$target'"

    local q="SELECT (SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'X'), (SELECT COUNT(*) FROM X.catalog_product_entity)"
    echo ">> tables, products: local $(echo "${q//X/$DB}" | mysql_run -N | tr '\t' ' ') / $host $(ssh "$host" "mysql -N -e \"${q//X/$target}\"" 2>/dev/null | tr '\t' ' ')"
}

# One old URL: 200 as is, or 301 to a page that answers 200 (a 302 to the login page counts as 200:
# account pages and the garage need a login). Anything else, a second redirect included, fails.
check_one() {
    local p="$1" r code loc r2 code2 loc2
    r="$(curl -sk -o /dev/null --max-time 60 -w '%{http_code} %{redirect_url}' "$BASE$p")"
    code="${r%% *}"; loc="${r#* }"
    is_login() { case "$1" in */customer/account/login*) return 0 ;; esac; return 1; }
    case "$code" in
        200) echo "OK 200 $p" ;;
        302) if is_login "$loc"; then echo "OK login $p"; else echo "FAIL 302 $p -> $loc"; fi ;;
        301)
            r2="$(curl -sk -o /dev/null --max-time 60 -w '%{http_code} %{redirect_url}' "$loc")"
            code2="${r2%% *}"; loc2="${r2#* }"
            if [ "$code2" = 200 ] || { [ "$code2" = 302 ] && is_login "$loc2"; }; then echo "OK 301 $p"
            else echo "FAIL 301>$code2 $p -> $loc${loc2:+ -> $loc2}"; fi ;;
        *) echo "FAIL $code $p" ;;
    esac
}

cmd_check() {
    local env="$1" mode="${2:-300}" base engine prefix host tmp sample
    env_vars "$env"
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' RETURN
    # old Falcon URLs, minus CDR rewrites of inactive CMS pages (the '*-back' copies, 404 on Falcon too)
    if [ "$mode" = all ]; then sample=''; else sample="AND (u.description = 'Falcon 301' OR RAND() < $mode / t.n)"; fi
    echo "SELECT f.request_path FROM \`$REF_DB\`.url_rewrite f
          JOIN (SELECT entity_type, COUNT(*) n FROM \`$REF_DB\`.url_rewrite GROUP BY entity_type) t ON t.entity_type = f.entity_type
          LEFT JOIN url_rewrite u ON u.request_path = f.request_path AND u.store_id = 1
          LEFT JOIN cms_page c ON u.entity_type = 'cms-page' AND u.redirect_type = 0 AND c.page_id = u.entity_id
          WHERE f.store_id = 1 AND (c.page_id IS NULL OR c.is_active = 1) $sample" | mysql_run -N "$DB" > "$tmp/paths"
    echo ">> $(wc -l < "$tmp/paths" | tr -d ' ') URLs against $base"
    export BASE="$base"
    export -f check_one
    xargs -P "${CHECK_JOBS:-8}" -I{} bash -c 'check_one "$1"' _ {} < "$tmp/paths" > "$tmp/result"
    awk '{print $1, $2}' "$tmp/result" | sort | uniq -c
    if grep '^FAIL' "$tmp/result"; then return 1; fi
    echo ">> all OK"
}

case "${1:-}" in
    import) shift; cmd_import "$@" ;;
    ref)    shift; cmd_ref "$@" ;;
    data)   shift; cmd_data "$@" ;;
    apply)  shift; cmd_apply "$@" ;;
    push)   shift; cmd_push "$@" ;;
    analyze) shift; cmd_analyze ;;
    check)  shift; cmd_check "$@" ;;
    *) sed -n '2,21p' "$0"; exit 1 ;;
esac
