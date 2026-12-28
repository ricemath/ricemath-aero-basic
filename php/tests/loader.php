<?php

declare(strict_types=1);

// Loader order: RICEMATH_AERO_BASIC_LIB, then php/lib/, then the system search.
require __DIR__ . '/check.php';

use RiceMath\AeroBasic\AeroBasic;
use RiceMath\AeroBasic\AeroBasicException;
use RiceMath\AeroBasic\ErrorKind;
use RiceMath\AeroBasic\Library;

$good = getenv('RICEMATH_AERO_BASIC_LIB');
Check::that($good !== false && is_file($good), 'RICEMATH_AERO_BASIC_LIB names the built library');
Check::that(AeroBasic::version() !== '', 'the library loads from the variable');

// A wrong path in the variable: the exception names what was tried, and the next place is tried.
Library::reset();
putenv('RICEMATH_AERO_BASIC_LIB=/no/such/folder/libnone.so');
try {
    AeroBasic::version();
    Check::that(false, 'the system search found a library that must not be there');
} catch (AeroBasicException $e) {
    Check::that($e->kind === ErrorKind::Loader, 'the kind is Loader');
    foreach (['RICEMATH_AERO_BASIC_LIB', '/no/such/folder/libnone.so', 'php/lib', 'system search'] as $text) {
        Check::that(str_contains($e->getMessage(), $text), "the message names '{$text}'");
    }
}
// The variable works again.
Library::reset();
putenv('RICEMATH_AERO_BASIC_LIB=' . $good);
Check::that(AeroBasic::version() !== '', 'the library loads again');
Check::finish('loader');
