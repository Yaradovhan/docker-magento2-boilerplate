#!/usr/bin/env python3
"""Filter a CDR mysqldump into a Falcon base database.

Reads a MariaDB mysqldump on stdin, writes SQL on stdout:
  * DROP  - ad-hoc backup/temp tables: neither structure nor data;
  * EMPTY - CDR orders/customers/reviews/coupons/admins/integrations, logs, caches
            and index tables: structure only (no INSERTs), so CDR personal data
            never reaches the Falcon database and indexes are rebuilt by reindex;
  * everything else (catalog, EAV, fitment, notes, vehicle pages, CMS, URLs,
    config) is kept as is.
Also strips the MariaDB 11 sandbox line, all triggers (mview triggers are
recreated by `indexer:set-mode schedule`) and view DEFINERs.

Usage:
  gzip -dc dump.sql.gz | python3 -I cdr-dump-filter.py > filtered.sql
  python3 -I cdr-dump-filter.py --classify sizes.tsv   # dry run: table<TAB>bytes per line
"""
import re
import sys

DROP = re.compile(r"""^(
    bkp_.* | cdr_.*backup.* | cdr_parent_price_backup.* | .*_bak_\d+ |
    special_(price|dates)_backup_\d+ | .*__temp[0-9a-f]+
)$""", re.X)

KEEP_SALES = {
    'sales_order_status', 'sales_order_status_label', 'sales_order_status_state',
    'sales_sequence_meta', 'sales_sequence_profile',
}

EMPTY = re.compile(r"""^(
    # orders, quotes, payments
    sales_.* | sequence_.* | quote.* | stripe_.* | braintree_.* | paypal_(billing_agreement.*|payment_transaction|settlement_report.*|cert) |
    vault_payment_token.* | hitpay_.* | gift_message | downloadable_link_purchased.* | inventory_reservation |
    inventory_order_notification | inventory_pickup_location_(order|quote_address) | inventory_shipment_source |
    tax_order_aggregated_.* | magefan_gtm_transaction | iwmart_makeanoffer |
    # customers and their data
    customer_(entity.*|address_entity.*|grid_flat|log|visitor) | wishlist.* | persistent_session |
    login_as_customer.* | magento_login_as_customer_log | magelab_garage.* | product_alert_.* |
    catalog_compare_.* | catalog_product_frontend_action | search_query | sendfriend_log | captcha_log |
    password_reset_request_event | magelab_signup_reward_email |
    # reviews, coupons, newsletter
    review | review_(detail|store|entity_summary) | rating_option_vote.* | salesrule.* |
    newsletter_(subscriber|queue.*|problem) |
    # admins, integrations, tokens
    admin_(user|user_session|user_expiration|passwords|adobe_ims_webapi|analytics_usage_version_log|system_messages) |
    adobe_user_profile | oauth_.* | integration | jwt_auth_revoked | ui_bookmark | release_notification_viewer_log |
    kl_.* | mageplaza_smtp_.* | amasty_ga4_client_data | magelab_google_ads_export_log |
    # logs, queues, caches, reports, history
    cron_schedule | session | cache | cache_tag | queue_message.* | queue_lock | queue_poison_pill |
    magento_(bulk|operation|acknowledged_bulk|logging_event.*) | report_(event|viewed_product_.*|compared_product_index) |
    reporting_.* | import_history | importexport_importdata | magebees_import_history |
    magedelight_redditpixel_pixelrealtimelog | data_exporter_uuid | stores_data_exporter.* |
    magelab_priceupdate_(backup|run) | magelab_automotive_description_backup |
    # index tables (rebuilt by reindex)
    .*_cl | .*_replica | .*_idx | .*_tmp | catalog_product_index_.* | catalog_category_product_index.* |
    catalogrule_product | catalogrule_product_price | catalogrule_group_website |
    cataloginventory_stock_status | catalog_product_flat_\d+ | catalog_category_flat_store_\d+ |
    catalog_product_bundle_(price|stock)_index | amasty_feed_valid_products.* | design_config_grid_flat
)$""", re.X)


def classify(table):
    if DROP.match(table):
        return 'drop'
    if table in KEEP_SALES:
        return 'keep'
    if EMPTY.match(table):
        return 'empty'
    return 'keep'


def run_classify(path):
    totals = {'keep': 0, 'empty': 0, 'drop': 0}
    rows = []
    for line in open(path):
        t, b = line.rstrip('\n').split('\t')
        c = classify(t)
        totals[c] += int(b)
        rows.append((c, int(b), t))
    for c in ('keep', 'empty', 'drop'):
        print(f"== {c}: {totals[c] / 1e9:.2f} GB")
        for cc, b, t in sorted(rows, key=lambda r: -r[1]):
            if cc == c and (c != 'keep' or b > 20_000_000):
                print(f"   {b / 1e6:9.1f} MB  {t}")


TABLE_HDR = re.compile(rb'^-- (?:Table structure for table|Dumping data for table|Temporary table structure for view) `([^`]+)`')


def run_filter():
    out = sys.stdout.buffer
    mode = 'keep'
    in_trigger = False
    in_skipped_insert = False
    read = 0
    next_report = 1 << 30
    for line in sys.stdin.buffer:
        read += len(line)
        if read >= next_report:
            sys.stderr.write(f"filter: {read / 1e9:.1f} GB read\n")
            sys.stderr.flush()
            next_report += 1 << 30
        if in_skipped_insert:
            # MariaDB 11 mysqldump writes one row per line: "(..),\n" ... "(..);\n"
            if line.rstrip().endswith(b';'):
                in_skipped_insert = False
            continue
        if line.startswith(b'/*M!999999'):
            continue
        if in_trigger:
            if line.startswith(b'DELIMITER ;') and not line.startswith(b'DELIMITER ;;'):
                in_trigger = False
            continue
        if line.startswith(b'DELIMITER ;;'):
            in_trigger = True
            continue
        if line.startswith(b'/*!50013 DEFINER='):
            continue
        m = TABLE_HDR.match(line)
        if m:
            mode = classify(m.group(1).decode())
        elif line.startswith(b'-- Final view structure') or line.startswith(b'-- Dump completed'):
            mode = 'keep'
        if mode == 'drop':
            continue
        if mode == 'empty' and line.startswith(b'INSERT INTO '):
            in_skipped_insert = not line.rstrip().endswith(b';')
            continue
        out.write(line)


if __name__ == '__main__':
    if len(sys.argv) == 3 and sys.argv[1] == '--classify':
        run_classify(sys.argv[2])
    else:
        run_filter()
