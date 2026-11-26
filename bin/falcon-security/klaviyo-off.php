<?php
/**
 * Falcon prod (plan 2.9): switch Klaviyo off. The integration is CDR's (crossdrilledrotors@gmail.com).
 *   ssh falcon_prod 'cd ~/www/current && DRY_RUN=1 php' < bin/falcon-security/klaviyo-off.php
 *   ssh falcon_prod 'cd ~/www/current && php' < bin/falcon-security/klaviyo-off.php
 * - every klaviyo_reclaim_* enable / consent flag -> 0 at every scope (keys and lists stay, so it can be switched back on);
 * - the "Klaviyo Oauth" integration -> inactive, its access tokens -> revoked (Magento Analytics is not touched);
 * - affected rows are saved first to ~/quarantine-YYYYMMDD/klaviyo-*.json (chmod 600). One transaction.
 * Values of key / token / secret paths are never printed.
 * After: php bin/magento cache:clean config full_page
 */
$c = (include 'app/etc/env.php')['db']['connection']['default'];
$db = new PDO("mysql:host={$c['host']};dbname={$c['dbname']};charset=utf8mb4", $c['username'], $c['password'],
    [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC]);

$flags = ['klaviyo_reclaim_general/general/enable',
    'klaviyo_reclaim_consent_at_checkout/email_consent/is_active',
    'klaviyo_reclaim_consent_at_checkout/sms_consent/is_active'];
$in = "'" . implode("','", $flags) . "'";

$show = function () use ($db) {
    echo "config klaviyo_reclaim_*:\n";
    foreach ($db->query("SELECT config_id, scope, scope_id, path, value FROM core_config_data
                         WHERE path LIKE 'klaviyo%' ORDER BY path, scope, scope_id") as $r) {
        $v = preg_match('/key|token|secret|password/i', $r['path'])
            ? ($r['value'] === null || $r['value'] === '' ? '(empty)' : '(set, hidden)') : $r['value'];
        echo "  {$r['scope']}/{$r['scope_id']}\t{$r['path']} = $v\n";
    }
    echo "integrations:\n";
    foreach ($db->query("SELECT i.integration_id, i.name, i.status, i.consumer_id,
                           (SELECT COUNT(*) FROM oauth_token t WHERE t.consumer_id = i.consumer_id AND t.revoked = 0) live_tokens
                         FROM integration i") as $r) {
        echo "  {$r['integration_id']}\t{$r['name']}\tstatus={$r['status']}\tlive_tokens={$r['live_tokens']}\n";
    }
};

$show();
$integ = $db->query("SELECT * FROM integration WHERE name LIKE 'Klaviyo%'")->fetchAll();
if (getenv('DRY_RUN')) exit("DRY_RUN: nothing changed\n");

$consumers = array_filter(array_map(fn($r) => (int)$r['consumer_id'], $integ));
$cin = $consumers ? implode(',', $consumers) : '0';
$dir = getenv('HOME') . '/quarantine-' . date('Ymd');
is_dir($dir) || mkdir($dir, 0700, true);
$backup = "$dir/klaviyo-" . date('His') . '.json';
$dump = [
    'core_config_data' => $db->query("SELECT * FROM core_config_data WHERE path IN ($in)")->fetchAll(),
    'integration' => $integ,
    'oauth_token' => $db->query("SELECT entity_id, consumer_id, type, revoked, authorized, created_at
                                 FROM oauth_token WHERE consumer_id IN ($cin)")->fetchAll(),
];
file_put_contents($backup, json_encode($dump, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES)) or exit("backup failed\n");
chmod($backup, 0600);
echo "backup: $backup\n";

$db->beginTransaction();
try {
    $f = $db->exec("UPDATE core_config_data SET value = '0' WHERE path IN ($in)");
    $ins = $db->prepare("INSERT INTO core_config_data (scope, scope_id, path, value) VALUES ('default', 0, ?, '0')
                         ON DUPLICATE KEY UPDATE value = '0'");
    foreach ($flags as $p) $ins->execute([$p]);
    $i = $db->exec("UPDATE integration SET status = 0 WHERE name LIKE 'Klaviyo%'");
    $t = $db->exec("UPDATE oauth_token SET revoked = 1 WHERE consumer_id IN ($cin) AND revoked = 0");
    $db->commit();
} catch (Throwable $e) {
    $db->rollBack();
    exit("ROLLED BACK, nothing changed: {$e->getMessage()}\n");
}
echo "flags set to 0: $f rows (+ default rows ensured); integrations off: $i; tokens revoked: $t\n\nafter:\n";
$show();
