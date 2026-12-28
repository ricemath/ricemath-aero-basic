<?php

declare(strict_types=1);

namespace RiceMath\AeroBasic;

/** The results of a propagate call, and the gradient (one row for each result) when asked for. */
final readonly class Propagated
{
    /**
     * @param list<MeasuredOut> $outputs
     * @param list<float>|null $gradient
     */
    public function __construct(public array $outputs, public ?array $gradient = null)
    {
    }
}
