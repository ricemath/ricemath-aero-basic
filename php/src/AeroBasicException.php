<?php

declare(strict_types=1);

namespace RiceMath\AeroBasic;

/** The one exception of the package. It carries the fields of the C error detail. */
final class AeroBasicException extends \RuntimeException
{
    public function __construct(
        string $message,
        public readonly ErrorKind $kind,
        public readonly int $argument = 0,
        public readonly string $field = '',
        public readonly string $reason = '',
        public readonly ?int $expected = null,
        public readonly ?int $found = null,
        public readonly ?int $index = null,
        public readonly ?float $expectedValue = null,
        public readonly ?float $foundValue = null,
    ) {
        parent::__construct($message, $kind->value);
    }
}
