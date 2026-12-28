<?php

declare(strict_types=1);

namespace RiceMath\AeroBasic;

/** A number with its standard deviation (zero for an exact input). */
final readonly class Measured
{
    public function __construct(public float $value, public float $stdDev = 0.0)
    {
    }
}
