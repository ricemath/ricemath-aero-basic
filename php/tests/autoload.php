<?php

declare(strict_types=1);

// Load the package classes without Composer.
spl_autoload_register(static function (string $class): void {
    $prefix = 'RiceMath\\AeroBasic\\';
    if (str_starts_with($class, $prefix)) {
        $file = dirname(__DIR__) . '/src/' . substr($class, strlen($prefix)) . '.php';
        if (is_file($file)) {
            require $file;
        }
    }
});
