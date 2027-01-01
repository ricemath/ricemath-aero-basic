<?php

declare(strict_types=1);

// The page: no "in preparation" line, a table entry for every function, and an example that runs.
require __DIR__ . '/check.php';

$page = file_get_contents(dirname(__DIR__) . '/README.md') ?: '';
Check::that($page !== '', 'php/README.md is empty');
Check::that(!str_contains($page, '<!-- package: in preparation -->'), 'the page says in preparation');
Check::that(!str_contains($page, 'composer require ricemath/'), 'the page has a composer require command');

$source = '';
$names = [];
foreach (glob(repoRoot() . '/capi/include/*.h') ?: [] as $header) {
    foreach (file($header, FILE_IGNORE_NEW_LINES) ?: [] as $line) {
        if (preg_match('/^(?:int32_t |const char \*)rm_aero_?basic_(\w+)\(/', $line, $m)) {
            $names[] = $m[1];
        }
    }
}
foreach ($names as $name) {
    // The number forms of this language come with their own task.
    if (preg_match('/^(.+)_(f32|ratio|i64)$/', $name, $b) === 1 && in_array($b[1], $names, true)) {
        continue;
    }
    $method = camelCase($name);
    Check::that(str_contains($page, "`{$method}`"), "the table of the page has no entry for {$method}");
    $source .= $method;
}
Check::that($source !== '', 'the headers have no function');

// Take the example and its output from the page, run the example and compare.
$ok = preg_match('/<!-- example of PHP Example -->\R+```php\R(.*?)```/s', $page, $code) === 1
    && preg_match('/<!-- expected output of PHP Example -->\R+```text\R(.*?)```/s', $page, $want) === 1;
Check::that($ok, 'the page has no example or no expected output');
if ($ok) {
    $dir = repoRoot() . '/target/php';
    if (!is_dir($dir)) {
        mkdir($dir, 0o777, true);
    }
    $file = $dir . '/example.php';
    file_put_contents($file, $code[1]);
    $command = escapeshellarg(PHP_BINARY) . ' -d ffi.enable=1 -d error_reporting=-1 -d auto_prepend_file='
        . escapeshellarg(__DIR__ . '/autoload.php') . ' ' . escapeshellarg($file) . ' 2>&1';
    $lines = [];
    exec($command, $lines, $status);
    Check::that($status === 0, 'the example ends with an error: ' . implode("\n", $lines));
    Check::that(implode("\n", $lines) . "\n" === $want[1], "the example output differs:\n" . implode("\n", $lines));
}
Check::finish('page');
