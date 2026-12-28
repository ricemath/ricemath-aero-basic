<?php

declare(strict_types=1);

require __DIR__ . '/autoload.php';

error_reporting(E_ALL);
set_error_handler(static function (int $no, string $text, string $file, int $line): bool {
    fwrite(STDERR, "PHP message: {$text} in {$file}:{$line}\n");
    exit(1);
});

/** Count the checks and the failures of one test program. */
final class Check
{
    public static int $count = 0;
    public static int $failed = 0;

    public static function that(bool $ok, string $message): void
    {
        self::$count++;
        if (!$ok) {
            self::$failed++;
            fwrite(STDERR, "FAIL: {$message}\n");
        }
    }

    /** Print the result line and return the exit code. */
    public static function finish(string $name): never
    {
        echo $name . ': ' . self::$count . ' checks, ' . self::$failed . " failed\n";
        exit(self::$failed === 0 ? 0 : 1);
    }
}

/** Return the root folder of the repository. */
function repoRoot(): string
{
    return dirname(__DIR__, 2);
}

/** Return the lower camel case of a snake case name. */
function camelCase(string $name): string
{
    $parts = explode('_', $name);
    return array_shift($parts) . implode('', array_map('ucfirst', $parts));
}
