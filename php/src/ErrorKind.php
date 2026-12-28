<?php

declare(strict_types=1);

namespace RiceMath\AeroBasic;

/** The kind of an error: the low byte of a C result code, or `Loader` when the library does not load. */
enum ErrorKind: int
{
    case InvalidInput = 1;
    case NotFinite = 2;
    case NotConverged = 3;
    case Singular = 4;
    case NullPointer = 5;
    case Panic = 6;
    case UnknownError = 7;
    case BadStdDev = 8;
    case BadCorrelation = 9;
    case Unavailable = 10;
    case Loader = 100;

    /** Return the kind of a packed C code; an unknown number gives `UnknownError`. */
    public static function fromCode(int $code): self
    {
        return self::tryFrom($code & 0xff) ?? self::UnknownError;
    }
}
