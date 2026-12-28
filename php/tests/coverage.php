<?php

declare(strict_types=1);

// Every function of the C headers needs a call in the wrapper or a line in not-in-this-package.tsv.
require __DIR__ . '/check.php';

$names = [];
foreach (glob(repoRoot() . '/capi/include/*.h') ?: [] as $header) {
    foreach (file($header, FILE_IGNORE_NEW_LINES) ?: [] as $line) {
        if (preg_match('/^(?:int32_t |const char \*)(rm_aero_?basic_\w+)\(/', $line, $m)) {
            $names[$m[1]] = true;
        }
    }
}
Check::that(count($names) > 0, 'the headers have no function');

$source = '';
foreach (glob(dirname(__DIR__) . '/src/*.php') ?: [] as $file) {
    $source .= file_get_contents($file);
}
$skipped = [];
foreach (file(dirname(__DIR__) . '/not-in-this-package.tsv', FILE_IGNORE_NEW_LINES) ?: [] as $line) {
    if ($line === '' || $line[0] === '#') {
        continue;
    }
    [$function, $reason] = array_pad(explode("\t", $line, 2), 2, '');
    Check::that(trim($reason) !== '', "{$function} has no reason in not-in-this-package.tsv");
    $skipped[$function] = true;
}
foreach (array_keys($names) as $name) {
    $called = str_contains($source, '->' . $name . '(') || str_contains($source, "'" . $name . "'");
    Check::that($called || isset($skipped[$name]), "{$name} has no call and no reason");
}
foreach (array_keys($skipped) as $name) {
    Check::that(isset($names[$name]), "{$name} is in not-in-this-package.tsv but not in the headers");
}
Check::finish('coverage (' . count($names) . ' functions in the headers)');
