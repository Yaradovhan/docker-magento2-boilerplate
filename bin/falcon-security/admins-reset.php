<?php
/**
 * Falcon prod (plan 2.9): delete EVERY admin user except KEEP (comma-separated: the fresh one you just created,
 * plus any to keep, e.g. the client's).
 * Run from the live release; the rows are saved first to ~/quarantine-YYYYMMDD/admins-*.json (chmod 600):
 *   ssh falcon_prod 'cd ~/www/current && KEEP=<new username> DRY_RUN=1 php' < bin/falcon-security/admins-reset.php
 *   ssh falcon_prod 'cd ~/www/current && KEEP=<new username> php' < bin/falcon-security/admins-reset.php
 * One transaction: user roles (authorization_role, user_type 2) + admin_user; FKs cascade to
 * admin_user_session / admin_passwords / oauth_token (admin_id), so deleted users are logged out.
 */
$keepList = array_values(array_filter(array_map('trim', explode(',', (string)getenv('KEEP')))));
$keepList ?: exit("set KEEP=<username of the new admin>[,<other username to keep>]\n");
$c = (include 'app/etc/env.php')['db']['connection']['default'];
$db = new PDO("mysql:host={$c['host']};dbname={$c['dbname']};charset=utf8mb4", $c['username'], $c['password'],
    [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC]);

$k = $db->prepare('SELECT user_id, is_active FROM admin_user WHERE username = ?');
$roleOk = $db->prepare("SELECT COUNT(*) FROM authorization_role WHERE user_type = '2' AND user_id = ?");
$ids = [];
foreach ($keepList as $keep) {
    $k->execute([$keep]);
    $row = $k->fetch() ?: exit("KEEP user '$keep' not found - create it first (bin/magento admin:user:create)\n");
    $row['is_active'] == 1 or exit("KEEP user '$keep' is not active\n");
    $roleOk->execute([$row['user_id']]);
    $roleOk->fetchColumn() > 0 or exit("KEEP user '$keep' has no role - it could not log in\n");
    $ids[] = (int)$row['user_id'];
}
$in = implode(',', $ids);

$victims = $db->query("SELECT user_id, username, email, is_active, logdate FROM admin_user WHERE user_id NOT IN ($in)")->fetchAll();
echo 'keep: ', implode(', ', $keepList), " (ids $in)\ndelete ", count($victims), ":\n";
foreach ($victims as $v) {
    echo "  {$v['user_id']}\t{$v['username']}\t{$v['email']}\tactive={$v['is_active']}\tlast={$v['logdate']}\n";
}
if (!$victims) exit("nothing to delete\n");
if (getenv('DRY_RUN')) exit("DRY_RUN: nothing changed\n");

$dir = getenv('HOME') . '/quarantine-' . date('Ymd');
is_dir($dir) || mkdir($dir, 0700, true);
$backup = "$dir/admins-" . date('His') . '.json';
$dump = [];
foreach ([
    'admin_user' => "SELECT * FROM admin_user WHERE user_id NOT IN ($in)",
    'authorization_role' => "SELECT * FROM authorization_role WHERE user_type = '2' AND user_id NOT IN ($in)",
    'admin_passwords' => "SELECT * FROM admin_passwords WHERE user_id NOT IN ($in)",
] as $t => $q) {
    $dump[$t] = $db->query($q)->fetchAll();
}
file_put_contents($backup, json_encode($dump, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES)) or exit("backup failed\n");
chmod($backup, 0600);
echo "backup: $backup\n";

$db->beginTransaction();
try {
    $r = $db->exec("DELETE FROM authorization_role WHERE user_type = '2' AND user_id NOT IN ($in)");
    $u = $db->exec("DELETE FROM admin_user WHERE user_id NOT IN ($in)");
    $db->commit();
} catch (Throwable $e) {
    $db->rollBack();
    exit("ROLLED BACK, nothing deleted: {$e->getMessage()}\n");
}
echo "deleted $u admin users, $r user roles\n";
foreach ($db->query('SELECT user_id, username, email, is_active FROM admin_user') as $v) {
    echo "left: {$v['user_id']}\t{$v['username']}\t{$v['email']}\tactive={$v['is_active']}\n";
}
echo 'admin sessions left: ', $db->query('SELECT COUNT(*) FROM admin_user_session')->fetchColumn(), "\n";
