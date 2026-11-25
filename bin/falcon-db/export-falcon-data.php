<?php
/**
 * Read-only SQL export of Falcon's OWN data created after the CDR clone (May 2026): orders with all
 * their documents, customers with addresses, newsletter subscribers, plus the customer EAV attribute
 * map and the max sequence values. Runs in a Magento root on the server, reads app/etc/env.php:
 *
 *   ssh falcon_prod 'cd ~/www/current && php' < export-falcon-data.php > falcon_data.sql
 *
 * The output recreates the tables (Falcon's structure) in the target database (falcon_ref);
 * sql/40-falcon-data.sql then copies the rows into the CDR-based database column by column.
 */
const LAST_CLONED_ORDER = '100036147';   // last order shared with CDR (2026-05-20)
const CLONE_DATE = '2026-05-21';
$err = fopen('php://stderr', 'w');   // STDERR is undefined when the script itself comes via stdin

$env = include 'app/etc/env.php';
$c = $env['db']['connection']['default'];
$pdo = new PDO('mysql:host=' . $c['host'] . ';dbname=' . $c['dbname'] . ';charset=utf8mb4', $c['username'], $c['password']);
$pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
$pdo->exec('SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ');
$pdo->exec('START TRANSACTION READ ONLY');

$col = fn(string $sql): array => $pdo->query($sql)->fetchAll(PDO::FETCH_COLUMN);
$in = fn(array $ids): string => $ids ? implode(',', array_map('intval', $ids)) : '-1';

$cut = (int)$pdo->query("SELECT entity_id FROM sales_order WHERE increment_id = '" . LAST_CLONED_ORDER . "'")->fetchColumn();
if (!$cut) {
    fwrite($err, "cut order not found\n");
    exit(1);
}
$orders = $col("SELECT entity_id FROM sales_order WHERE entity_id > $cut");
$o = $in($orders);
$customers = $col("SELECT entity_id FROM customer_entity WHERE created_at >= '" . CLONE_DATE . "'
    UNION SELECT customer_id FROM sales_order WHERE entity_id IN ($o) AND customer_id IS NOT NULL");
$cu = $in($customers);
$a = $in($col("SELECT entity_id FROM customer_address_entity WHERE parent_id IN ($cu)"));
$inv = $in($col("SELECT entity_id FROM sales_invoice WHERE order_id IN ($o)"));
$shp = $in($col("SELECT entity_id FROM sales_shipment WHERE order_id IN ($o)"));
$crm = $in($col("SELECT entity_id FROM sales_creditmemo WHERE order_id IN ($o)"));
$tax = $in($col("SELECT tax_id FROM sales_order_tax WHERE order_id IN ($o)"));

$tables = [
    'sales_order' => "entity_id IN ($o)",
    'sales_order_grid' => "entity_id IN ($o)",
    'sales_order_item' => "order_id IN ($o)",
    'sales_order_address' => "parent_id IN ($o)",
    'sales_order_payment' => "parent_id IN ($o)",
    'sales_order_status_history' => "parent_id IN ($o)",
    'sales_order_tax' => "order_id IN ($o)",
    'sales_order_tax_item' => "tax_id IN ($tax)",
    'sales_payment_transaction' => "order_id IN ($o)",
    'sales_invoice' => "entity_id IN ($inv)",
    'sales_invoice_grid' => "entity_id IN ($inv)",
    'sales_invoice_item' => "parent_id IN ($inv)",
    'sales_invoice_comment' => "parent_id IN ($inv)",
    'sales_shipment' => "entity_id IN ($shp)",
    'sales_shipment_grid' => "entity_id IN ($shp)",
    'sales_shipment_item' => "parent_id IN ($shp)",
    'sales_shipment_track' => "parent_id IN ($shp)",
    'sales_shipment_comment' => "parent_id IN ($shp)",
    'sales_creditmemo' => "entity_id IN ($crm)",
    'sales_creditmemo_grid' => "entity_id IN ($crm)",
    'sales_creditmemo_item' => "parent_id IN ($crm)",
    'sales_creditmemo_comment' => "parent_id IN ($crm)",
    'customer_entity' => "entity_id IN ($cu)",
    'customer_entity_datetime' => "entity_id IN ($cu)",
    'customer_entity_decimal' => "entity_id IN ($cu)",
    'customer_entity_int' => "entity_id IN ($cu)",
    'customer_entity_text' => "entity_id IN ($cu)",
    'customer_entity_varchar' => "entity_id IN ($cu)",
    'customer_address_entity' => "entity_id IN ($a)",
    'customer_address_entity_datetime' => "entity_id IN ($a)",
    'customer_address_entity_decimal' => "entity_id IN ($a)",
    'customer_address_entity_int' => "entity_id IN ($a)",
    'customer_address_entity_text' => "entity_id IN ($a)",
    'customer_address_entity_varchar' => "entity_id IN ($a)",
    'newsletter_subscriber' => "change_status_at >= '" . CLONE_DATE . "'",
    'eav_attribute' => 'entity_type_id IN (1, 2)',
];

$q = fn($v) => $v === null ? 'NULL' : $pdo->quote((string)$v);
echo "-- Falcon own data export, " . gmdate('Y-m-d H:i:s') . " UTC\nSET FOREIGN_KEY_CHECKS = 0;\nSET SESSION sql_mode = 'NO_AUTO_VALUE_ON_ZERO';\n";
foreach ($tables as $t => $where) {
    $create = $pdo->query("SHOW CREATE TABLE `$t`")->fetch(PDO::FETCH_NUM)[1];
    // staging copy without foreign keys (the referenced tables are not exported)
    $create = preg_replace('/^\s*CONSTRAINT `[^`]+` FOREIGN KEY .*\R?/m', '', $create);
    $create = preg_replace('/,\s*\R\)/', "\n)", $create);
    echo "\nDROP TABLE IF EXISTS `$t`;\n$create;\n";
    $st = $pdo->query("SELECT * FROM `$t` WHERE $where");
    $n = 0;
    while ($r = $st->fetch(PDO::FETCH_ASSOC)) {
        if ($n === 0) {
            echo "INSERT INTO `$t` (`" . implode('`,`', array_keys($r)) . "`) VALUES\n";
        } else {
            echo ",\n";
        }
        echo '(' . implode(',', array_map($q, $r)) . ')';
        $n++;
    }
    if ($n) {
        echo ";\n";
    }
    fwrite($err, sprintf("%-36s %d\n", $t, $n));
}
echo "\nDROP TABLE IF EXISTS `falcon_sequence`;\nCREATE TABLE `falcon_sequence` (`name` VARCHAR(64) PRIMARY KEY, `max_value` INT UNSIGNED NOT NULL);\n";
foreach (['order', 'invoice', 'shipment', 'creditmemo'] as $s) {
    $max = (int)$pdo->query("SELECT IFNULL(MAX(sequence_value), 0) FROM sequence_{$s}_1")->fetchColumn();
    echo "INSERT INTO `falcon_sequence` VALUES ('sequence_{$s}_1', $max);\n";
}
echo "SET FOREIGN_KEY_CHECKS = 1;\n";
$pdo->exec('COMMIT');
