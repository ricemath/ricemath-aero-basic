<?php

declare(strict_types=1);

namespace RiceMath\AeroBasic;

use FFI;
use FFI\CData;

/** Helpers for the generated wrapper: buffers, results and errors. */
final class Marshal
{
    /**
     * Make a C array of `$type` with room for `$n` numbers .
     *
     * @param list<float|int>|null $init
     */
    public static function buffer(string $type, int $n, ?array $init = null): CData
    {
        $buffer = Library::ffi()->new($type . '[' . max(1, $n) . ']');
        if ($init !== null) {
            $i = 0;
            foreach ($init as $v) {
                $buffer[$i++] = $v;
            }
        }
        return $buffer;
    }

    /**
     * Read `$n` numbers of a C array.
     *
     * @return list<float>
     */
    public static function read(?CData $buffer, int $n): array
    {
        $out = [];
        for ($i = 0; $i < $n && $buffer !== null; $i++) {
            $out[] = (float) $buffer[$i];
        }
        return $out;
    }

    /** Make a C measured struct of `$type` from a Measured. */
    public static function measured(string $type, Measured $m): CData
    {
        $c = Library::ffi()->new($type);
        $c->value = $m->value;
        $c->std_dev = $m->stdDev;
        return $c;
    }

    /** Read a C measured_out struct. */
    public static function measuredOut(CData $c): MeasuredOut
    {
        return new MeasuredOut((float) $c->value, (float) $c->std_dev, (int) $c->note);
    }

    /**
     * Read a C result struct with one measured_out field for each name.
     *
     * @param list<string> $names
     */
    public static function fields(CData $c, array $names): MeasuredResult
    {
        $out = [];
        foreach ($names as $name) {
            $out[$name] = self::measuredOut($c->$name);
        }
        return new MeasuredResult($out);
    }

    /** Throw the exception of a C result code that is not zero. */
    public static function check(int $code, CData $d): void
    {
        if ($code === 0) {
            return;
        }
        $set = (int) $d->set;
        $kind = ErrorKind::fromCode($code);
        $field = FFI::string($d->field);
        $reason = FFI::string($d->reason);
        $text = "{$kind->name}: {$reason}" . ($field !== '' ? " (field {$field})" : '');
        throw new AeroBasicException(
            $text,
            $kind,
            $code >> 8,
            $field,
            $reason,
            ($set & 1) ? (int) $d->expected : null,
            ($set & 2) ? (int) $d->found : null,
            ($set & 4) ? (int) $d->index : null,
            ($set & 8) ? (float) $d->expected_value : null,
            ($set & 16) ? (float) $d->found_value : null,
        );
    }

    /**
     * Call a propagate function: values, standard deviations, optional correlation matrix.
     *
     * @param list<float> $values
     * @param list<float> $stdDevs
     * @param list<float>|null $corr row-major, one row for each input
     * @param list<int> $before exact integer arguments in front of the values
     * @param list<int> $after exact integer arguments between the correlation and the output
     */
    public static function propagate(
        string $name,
        string $elem,
        int $outputs,
        array $values,
        array $stdDevs,
        ?array $corr,
        bool $gradient,
        array $before = [],
        array $after = [],
    ): Propagated {
        $f = Library::ffi();
        $d = $f->new('RmAerobasicErrorDetail');
        $n = count($values);
        $small = $elem === 'float';
        $out = $f->new(($small ? 'rm_measured_out_f32' : 'rm_measured_out') . '[' . $outputs . ']');
        $grad = $gradient ? self::buffer($elem, $outputs * $n) : null;
        $code = $f->$name(
            ...$before,
            ...[
                self::buffer($elem, $n, $values),
                self::buffer($elem, count($stdDevs), $stdDevs),
                $corr === null ? null : self::buffer($elem, count($corr), $corr),
            ],
            ...$after,
            ...[$out, $grad, FFI::addr($d)],
        );
        self::check($code, $d);
        $list = [];
        for ($i = 0; $i < $outputs; $i++) {
            $list[] = self::measuredOut($out[$i]);
        }
        return new Propagated($list, $grad === null ? null : self::read($grad, $outputs * $n));
    }
}
