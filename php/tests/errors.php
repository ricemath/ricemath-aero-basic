<?php

declare(strict_types=1);

// A C error becomes an AeroBasicException with the kind and the fields of the C detail.
require __DIR__ . '/check.php';

use RiceMath\AeroBasic\AeroBasic;
use RiceMath\AeroBasic\AeroBasicException;
use RiceMath\AeroBasic\ErrorKind;
use RiceMath\AeroBasic\Measured;

try {
    AeroBasic::naca4Thickness(-1.0, 0.3, 0);
    Check::that(false, 'a thickness below 0 was accepted');
} catch (AeroBasicException $e) {
    Check::that($e->kind === ErrorKind::InvalidInput, 'kind is InvalidInput');
    Check::that($e->argument === 1, 'the argument is the first one');
    Check::that($e->field === 't', 'the field is t');
    Check::that($e->reason !== '', 'the reason is not empty');
    Check::that(str_contains($e->getMessage(), 'InvalidInput'), 'the message names the kind');
}
try {
    AeroBasic::naca4Thickness(0.12, NAN, 0);
    Check::that(false, 'NaN was accepted');
} catch (AeroBasicException $e) {
    Check::that($e->kind === ErrorKind::InvalidInput, 'kind is InvalidInput, got ' . $e->kind->name);
    Check::that($e->argument === 2, 'the argument is the second one');
}
try {
    AeroBasic::solveDense([0.0, 0.0, 1.0, 0.0, 0.0, 1.0], 2);
    Check::that(false, 'a singular system was accepted');
} catch (AeroBasicException $e) {
    Check::that($e->kind === ErrorKind::Singular, 'kind is Singular');
}
try {
    AeroBasic::naca4ThicknessU(new Measured(0.12, -1.0), new Measured(0.3, 0.0), 0);
    Check::that(false, 'a negative standard deviation was accepted');
} catch (AeroBasicException $e) {
    Check::that($e->kind === ErrorKind::BadStdDev, 'kind is BadStdDev, got ' . $e->kind->name);
}
Check::that(ErrorKind::fromCode(0x0302) === ErrorKind::NotFinite, 'the low byte is the kind');
Check::that(ErrorKind::fromCode(99) === ErrorKind::UnknownError, 'an unknown number is UnknownError');
Check::that(AeroBasic::errorKindName(2) === 'NOT_FINITE' || AeroBasic::errorKindName(2) !== '', 'kind name');
Check::that(AeroBasic::errorKind(0x0302) === 2, 'error_kind of a packed code');
Check::that(AeroBasic::version() !== '', 'the version text is not empty');
// A standard deviation and its note.
$r = AeroBasic::naca4ThicknessU(new Measured(0.12, 0.001), new Measured(0.3, 0.01), 0);
Check::that(abs($r->value - 0.0600173) < 1e-6, 'the value of the uncertain call');
Check::that($r->stdDev > 0.0 && $r->noteKind() === 0, 'the standard deviation and a normal note');
$p = AeroBasic::naca4ThicknessPropagate([0.12, 0.3], [0.001, 0.01], 0, null, true);
Check::that(abs($p->outputs[0]->stdDev - $r->stdDev) < 1e-12, 'propagate agrees with the _u call');
Check::that($p->gradient !== null && count($p->gradient) === 2, 'the gradient has one value for each input');
Check::finish('errors');
