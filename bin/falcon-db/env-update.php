<?php
/**
 * Falcon on the CDR engine: what a server's shared env.php needs (2.10 dev, launch on prod).
 *   - DB_NAME (optional): db/connection/default/dbname, e.g. the new devfalcon_cdr
 *   - indexer batch sizes for the 4.7M-product CDR catalog (docs/falcon-cdr-engine-plan.md, risks):
 *     with Magento's defaults the category index crawls and composite prices go one configurable per batch
 *
 * Runs from the deploy root and keeps a dated backup (chmod 600) next to env.php:
 *   ssh falcon_dev 'cd ~/www && DB_NAME=devfalcon_cdr php' < bin/falcon-db/env-update.php
 * DRY_RUN=1 prints the changes and writes nothing. Values of secret-looking keys are masked.
 */
$file = getenv('ENV_FILE') ?: 'shared/app/etc/env.php';
if (!is_file($file)) {
    fwrite(STDERR, "no $file (run from the deploy root, e.g. ~/www)\n");
    exit(1);
}
$env = include $file;
$new = $env;

if ($db = getenv('DB_NAME')) {
    $new['db']['connection']['default']['dbname'] = $db;
}
$new['indexer']['batch_size']['catalog_category_product'] = 5000;
$new['indexer']['batch_size']['catalog_product_price']['configurable'] = 3500000;

function flat(array $a, string $p = ''): array
{
    $out = [];
    foreach ($a as $k => $v) {
        $q = $p === '' ? (string)$k : "$p/$k";
        $out += is_array($v) ? flat($v, $q) : [$q => $v];
    }
    return $out;
}

$old = flat($env);
$changes = 0;
foreach (flat($new) as $path => $value) {
    if (array_key_exists($path, $old) && $old[$path] === $value) {
        continue;
    }
    $show = static fn($v) => preg_match('/pass|key|secret|token|salt|crypt/i', $path) ? '***' : var_export($v, true);
    echo $path, ': ', array_key_exists($path, $old) ? $show($old[$path]) : '(none)', ' -> ', $show($value), "\n";
    $changes++;
}
if (!$changes) {
    echo "env.php already up to date\n";
    exit(0);
}
if (getenv('DRY_RUN')) {
    echo "DRY_RUN: nothing written\n";
    exit(0);
}

$backup = $file . '.bak-' . date('Ymd-His');
copy($file, $backup) && chmod($backup, 0600) or exit("backup failed\n");
$tmp = $file . '.tmp';
file_put_contents($tmp, "<?php\nreturn " . var_export($new, true) . ";\n") && chmod($tmp, 0600) or exit("write failed\n");
rename($tmp, $file) or exit("rename failed\n");
if (function_exists('opcache_invalidate')) {
    opcache_invalidate($file, true);
}
if ((include $file) !== $new) {
    copy($backup, $file);
    exit("env.php did not read back as written, restored $backup\n");
}
echo "written, backup: $backup\n";
