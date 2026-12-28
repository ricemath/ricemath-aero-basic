<?php

declare(strict_types=1);

namespace RiceMath\AeroBasic;

/** The results of one uncertain call, by name, in the order of the plain call. */
final readonly class MeasuredResult
{
    /** @param array<string, MeasuredOut> $fields */
    public function __construct(public array $fields)
    {
    }

    /** Return one result by its name. */
    public function get(string $name): MeasuredOut
    {
        return $this->fields[$name]
            ?? throw new \OutOfBoundsException("no result named {$name}");
    }
}
