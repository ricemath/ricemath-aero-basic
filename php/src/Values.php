<?php

declare(strict_types=1);

namespace RiceMath\AeroBasic;

/** The numbers of a plain call, in the order of the C library. `extra` holds named output arrays. */
final readonly class Values
{
    /**
     * @param list<float> $values
     * @param array<string, list<float>> $extra
     */
    public function __construct(public array $values, public array $extra = [])
    {
    }
}
