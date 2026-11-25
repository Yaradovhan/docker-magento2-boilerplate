-- Falcon DB build, step 40: Falcon's own orders, customers and subscribers (created after the CDR clone).
-- Source: falcon_ref.* tables loaded from export-falcon-data.php (build.sh data <host>).
-- The CDR-based tables are empty (CDR data was never copied), so the rows keep their entity_id /
-- increment_id. Columns are copied by name (intersection of both structures). Rows already present
-- are left alone (INSERT IGNORE): on launch the DB is rebuilt from a fresh dump anyway.
-- Skipped silently when falcon_ref has no data tables.

DELIMITER //
CREATE OR REPLACE PROCEDURE falcon_copy_table(IN t VARCHAR(64))
BEGIN
    DECLARE cols TEXT DEFAULT NULL;
    IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = 'falcon_ref' AND table_name = t) THEN
        SELECT GROUP_CONCAT(CONCAT('`', c.column_name, '`') ORDER BY c.ordinal_position) INTO cols
        FROM information_schema.columns c
        JOIN information_schema.columns s
          ON s.table_schema = 'falcon_ref' AND s.table_name = c.table_name AND s.column_name = c.column_name
        WHERE c.table_schema = DATABASE() AND c.table_name = t;
        SET @falcon_copy_sql = CONCAT('INSERT IGNORE INTO `', t, '` (', cols, ') SELECT ', cols, ' FROM falcon_ref.`', t, '`');
        PREPARE stmt FROM @falcon_copy_sql;
        EXECUTE stmt;
        SET @falcon_copy_rows = ROW_COUNT();
        DEALLOCATE PREPARE stmt;
        IF @falcon_copy_rows > 0 THEN
            SELECT t AS copied_table, @falcon_copy_rows AS new_rows;
        END IF;
    END IF;
END //
DELIMITER ;

SET FOREIGN_KEY_CHECKS = 0;
SET SESSION sql_mode = 'NO_AUTO_VALUE_ON_ZERO';

-- customers first (orders reference them)
CALL falcon_copy_table('customer_entity');
CALL falcon_copy_table('customer_entity_datetime');
CALL falcon_copy_table('customer_entity_decimal');
CALL falcon_copy_table('customer_entity_int');
CALL falcon_copy_table('customer_entity_text');
CALL falcon_copy_table('customer_entity_varchar');
CALL falcon_copy_table('customer_address_entity');
CALL falcon_copy_table('customer_address_entity_datetime');
CALL falcon_copy_table('customer_address_entity_decimal');
CALL falcon_copy_table('customer_address_entity_int');
CALL falcon_copy_table('customer_address_entity_text');
CALL falcon_copy_table('customer_address_entity_varchar');

-- orders and their documents
CALL falcon_copy_table('sales_order');
CALL falcon_copy_table('sales_order_grid');
CALL falcon_copy_table('sales_order_item');
CALL falcon_copy_table('sales_order_address');
CALL falcon_copy_table('sales_order_payment');
CALL falcon_copy_table('sales_order_status_history');
CALL falcon_copy_table('sales_order_tax');
CALL falcon_copy_table('sales_order_tax_item');
CALL falcon_copy_table('sales_payment_transaction');
CALL falcon_copy_table('sales_invoice');
CALL falcon_copy_table('sales_invoice_grid');
CALL falcon_copy_table('sales_invoice_item');
CALL falcon_copy_table('sales_invoice_comment');
CALL falcon_copy_table('sales_shipment');
CALL falcon_copy_table('sales_shipment_grid');
CALL falcon_copy_table('sales_shipment_item');
CALL falcon_copy_table('sales_shipment_track');
CALL falcon_copy_table('sales_shipment_comment');
CALL falcon_copy_table('sales_creditmemo');
CALL falcon_copy_table('sales_creditmemo_grid');
CALL falcon_copy_table('sales_creditmemo_item');
CALL falcon_copy_table('sales_creditmemo_comment');

-- newsletter subscribers
CALL falcon_copy_table('newsletter_subscriber');
UPDATE newsletter_subscriber ns LEFT JOIN customer_entity ce ON ce.entity_id = ns.customer_id
SET ns.customer_id = 0 WHERE ns.customer_id <> 0 AND ce.entity_id IS NULL;

SET FOREIGN_KEY_CHECKS = 1;
DROP PROCEDURE falcon_copy_table;

-- order / invoice / shipment / credit memo numbering continues after Falcon's last number
DELIMITER //
CREATE OR REPLACE PROCEDURE falcon_bump_sequences()
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = 'falcon_ref' AND table_name = 'falcon_sequence') THEN
        INSERT IGNORE INTO sequence_order_1 (sequence_value)
            SELECT max_value FROM falcon_ref.falcon_sequence WHERE name = 'sequence_order_1' AND max_value > 0;
        INSERT IGNORE INTO sequence_invoice_1 (sequence_value)
            SELECT max_value FROM falcon_ref.falcon_sequence WHERE name = 'sequence_invoice_1' AND max_value > 0;
        INSERT IGNORE INTO sequence_shipment_1 (sequence_value)
            SELECT max_value FROM falcon_ref.falcon_sequence WHERE name = 'sequence_shipment_1' AND max_value > 0;
        INSERT IGNORE INTO sequence_creditmemo_1 (sequence_value)
            SELECT max_value FROM falcon_ref.falcon_sequence WHERE name = 'sequence_creditmemo_1' AND max_value > 0;
    END IF;
END //
DELIMITER ;
CALL falcon_bump_sequences();
DROP PROCEDURE falcon_bump_sequences;

SELECT 'orders' k, COUNT(*) n FROM sales_order
UNION ALL SELECT 'customers', COUNT(*) FROM customer_entity
UNION ALL SELECT 'subscribers', COUNT(*) FROM newsletter_subscriber
UNION ALL SELECT 'next order sequence', IFNULL(MAX(sequence_value), 0) + 1 FROM sequence_order_1;
