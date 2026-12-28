<?php

declare(strict_types=1);

namespace RiceMath\AeroBasic;

/** A result with its standard deviation and its note. Read the note of every result. */
final readonly class MeasuredOut
{
    public function __construct(public float $value, public float $stdDev, public int $note)
    {
    }

    /** Return the kind of the note: 0 is normal, 1 is a near-limit warning, 2 is no standard deviation. */
    public function noteKind(): int
    {
        return $this->note & 0xff;
    }

    /** Return true when the value is valid but an input is near its limit. */
    public function isWarning(): bool
    {
        return $this->noteKind() === 1;
    }

    /** Return true when the result has no standard deviation (value and deviation are NaN). */
    public function isUnavailable(): bool
    {
        return $this->noteKind() === 2;
    }

    /** Return the text of the note. */
    public function text(): string
    {
        return AeroBasic::noteText($this->note);
    }
}
