<?php

declare(strict_types=1);

namespace RiceMath\AeroBasic;

use FFI;

/** Loads the C library one time. Order: RICEMATH_AERO_BASIC_LIB, php/lib/, the system search. */
final class Library
{
    private static ?FFI $ffi = null;

    /** Return the FFI object of the C library. */
    public static function ffi(): FFI
    {
        return self::$ffi ??= self::load();
    }

    /** Forget the loaded library (for tests of the loader). */
    public static function reset(): void
    {
        self::$ffi = null;
    }

    /** Return the file name of the library for this system. */
    private static function fileName(): string
    {
        return match (PHP_OS_FAMILY) {
            'Darwin' => 'libricemath_aero_basic_capi.dylib',
            'Windows' => 'ricemath_aero_basic_capi.dll',
            default => 'libricemath_aero_basic_capi.so',
        };
    }

    private static function load(): FFI
    {
        if (!extension_loaded('ffi')) {
            throw new AeroBasicException('the PHP extension ffi is not loaded', ErrorKind::Loader);
        }
        $declarations = file_get_contents(__DIR__ . '/declarations.h');
        if ($declarations === false) {
            throw new AeroBasicException('declarations.h cannot be read', ErrorKind::Loader);
        }
        $tried = [];
        $env = getenv('RICEMATH_AERO_BASIC_LIB');
        $candidates = [];
        if ($env !== false && $env !== '') {
            $candidates[] = ['RICEMATH_AERO_BASIC_LIB', $env];
        }
        $candidates[] = ['php/lib', dirname(__DIR__) . '/lib/' . self::fileName()];
        $candidates[] = ['system search', self::fileName()];
        foreach ($candidates as [$where, $path]) {
            try {
                return FFI::cdef($declarations, $path);
            } catch (\Throwable $e) {
                $tried[] = "{$where}: {$path} ({$e->getMessage()})";
            }
        }
        throw new AeroBasicException(
            'the C library did not load; tried ' . implode('; ', $tried),
            ErrorKind::Loader,
        );
    }
}
