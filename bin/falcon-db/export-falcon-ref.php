<?php
/**
 * Read-only TSV export of Falcon reference data for the DB build (products + prices, categories,
 * url_rewrite, catalog rules). Runs in a Magento root on the server, reads app/etc/env.php:
 *
 *   ssh falcon_dev 'cd ~/www/current && php' < export-falcon-ref.php > falcon_ref.tsv
 *
 * Output: "##TABLE <name>" sections with tab-separated rows (MySQL LOAD DATA escaping), "##END".
 */
$env = include 'app/etc/env.php';
$c = $env['db']['connection']['default'];
$pdo = new PDO('mysql:host=' . $c['host'] . ';dbname=' . $c['dbname'] . ';charset=utf8mb4', $c['username'], $c['password'],
    [PDO::MYSQL_ATTR_USE_BUFFERED_QUERY => false]);
$pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
$pdo->exec('SET SESSION TRANSACTION READ ONLY');

$attr = function (string $code, int $type) use ($pdo): int {
    $st = $pdo->prepare('SELECT attribute_id FROM eav_attribute WHERE attribute_code = ? AND entity_type_id = ?');
    $st->execute([$code, $type]);
    $v = (int)$st->fetchColumn();
    $st->closeCursor();
    return $v;
};
$clean = fn($v) => $v === null ? '\N' : str_replace(["\\", "\t", "\n", "\r"], ["\\\\", "\\t", "\\n", "\\r"], (string)$v);
$dump = function (string $name, string $sql) use ($pdo, $clean): void {
    echo "##TABLE $name\n";
    $st = $pdo->query($sql);
    while ($r = $st->fetch(PDO::FETCH_NUM)) {
        echo implode("\t", array_map($clean, $r)), "\n";
    }
    $st->closeCursor();
};

$p = fn(string $code) => $attr($code, 4);
$k = fn(string $code) => $attr($code, 3);
$eav = fn(string $table, int $id, string $alias, int $store) =>
    "LEFT JOIN $table $alias ON $alias.entity_id = e.entity_id AND $alias.attribute_id = $id AND $alias.store_id = $store";

$dump('products', 'SELECT e.entity_id, e.sku, e.type_id, pr.value, sp.value, sf.value, st.value,
    COALESCE(s1.value, s0.value), COALESCE(v1.value, v0.value), COALESCE(u1.value, u0.value), COALESCE(n1.value, n0.value)
  FROM catalog_product_entity e '
    . $eav('catalog_product_entity_decimal', $p('price'), 'pr', 0) . ' '
    . $eav('catalog_product_entity_decimal', $p('special_price'), 'sp', 0) . ' '
    . $eav('catalog_product_entity_datetime', $p('special_from_date'), 'sf', 0) . ' '
    . $eav('catalog_product_entity_datetime', $p('special_to_date'), 'st', 0) . ' '
    . $eav('catalog_product_entity_int', $p('status'), 's0', 0) . ' '
    . $eav('catalog_product_entity_int', $p('status'), 's1', 1) . ' '
    . $eav('catalog_product_entity_int', $p('visibility'), 'v0', 0) . ' '
    . $eav('catalog_product_entity_int', $p('visibility'), 'v1', 1) . ' '
    . $eav('catalog_product_entity_varchar', $p('url_key'), 'u0', 0) . ' '
    . $eav('catalog_product_entity_varchar', $p('url_key'), 'u1', 1) . ' '
    . $eav('catalog_product_entity_varchar', $p('name'), 'n0', 0) . ' '
    . $eav('catalog_product_entity_varchar', $p('name'), 'n1', 1));

$dump('categories', 'SELECT e.entity_id, e.parent_id, e.path, e.level, COALESCE(n1.value, n0.value),
    COALESCE(k1.value, k0.value), COALESCE(p1.value, p0.value), COALESCE(a1.value, a0.value)
  FROM catalog_category_entity e '
    . $eav('catalog_category_entity_varchar', $k('name'), 'n0', 0) . ' '
    . $eav('catalog_category_entity_varchar', $k('name'), 'n1', 1) . ' '
    . $eav('catalog_category_entity_varchar', $k('url_key'), 'k0', 0) . ' '
    . $eav('catalog_category_entity_varchar', $k('url_key'), 'k1', 1) . ' '
    . $eav('catalog_category_entity_varchar', $k('url_path'), 'p0', 0) . ' '
    . $eav('catalog_category_entity_varchar', $k('url_path'), 'p1', 1) . ' '
    . $eav('catalog_category_entity_int', $k('is_active'), 'a0', 0) . ' '
    . $eav('catalog_category_entity_int', $k('is_active'), 'a1', 1));

$dump('url_rewrite', 'SELECT url_rewrite_id, entity_type, entity_id, request_path, target_path, redirect_type, store_id, metadata FROM url_rewrite');
$dump('catalogrule', 'SELECT rule_id, name, is_active, simple_action, discount_amount, from_date, to_date, stop_rules_processing, sort_order, conditions_serialized FROM catalogrule');
echo "##END\n";
