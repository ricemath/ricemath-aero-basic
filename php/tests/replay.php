<?php

declare(strict_types=1);

// Replay the data of the Java tests (ReplayTest, NativeComparisonTest) with the same tolerances.
require __DIR__ . '/check.php';

use RiceMath\AeroBasic\AeroBasic;
use RiceMath\AeroBasic\AeroBasicException;
use RiceMath\AeroBasic\Values;

const EPS64 = 2.220446049250313e-16;
const EPS32 = 1.1920928955078125e-7;

/** Return the data rows of a tab file (no comment, no head line). */
function rows(string $path): array
{
    $out = [];
    foreach (file($path, FILE_IGNORE_NEW_LINES) ?: [] as $line) {
        if ($line === '' || $line[0] === '#' || str_starts_with($line, 'function')) {
            continue;
        }
        $out[] = explode("\t", $line);
    }
    Check::that(count($out) > 0, "{$path} has no row");
    return $out;
}

function number(string $s): float
{
    return match ($s) {
        'nan' => NAN,
        'inf' => INF,
        '-inf' => -INF,
        default => (float) $s,
    };
}

/** Call a function by its C short name; the float form has the suffix F32. */
function call(string $name, bool $small, array $args): Values
{
    $method = camelCase($name) . ($small ? 'F32' : '');
    return AeroBasic::$method(...$args);
}

$count = 0;
$tested = [];
foreach ([false, true] as $small) {
    foreach (rows(repoRoot() . '/tests/fixtures/' . ($small ? 'cases_f32.tsv' : 'cases.tsv')) as $r) {
        $name = $r[0];
        $a = array_map('number', explode(',', $r[3]));
        $n = str_contains($r[1], ':') ? (int) explode(':', $r[1])[1] : 0;
        $te = str_starts_with($r[1], 'closed') ? 1 : 0;
        $extra = [];
        $args = [];
        switch ($name) {
            case 'solve_dense':
                $n = (int) ((sqrt(1 + 4 * count($a)) - 1) / 2);
                if ($n * ($n + 1) !== count($a)) {
                    $n = 0;
                }
                $args = [$a, $n];
                break;
            case 'hess_smith':
                $nodes = intdiv(count($a) - 1, 2);
                $args = [array_slice($a, 1), $a[0], array_fill(0, $nodes * ($nodes + 1), 0.0),
                    array_fill(0, max(0, $nodes - 1), 0.0)];
                break;
            case 'naca4_nodes':
                $args = [...$a, $te, $n + 1];
                break;
            default:
                $args = $a;
                if (in_array($name, ['naca4_thickness', 'naca4_surface', 'naca4_thickness_max', 'naca5_surface'], true)) {
                    $args[] = $te;
                }
                if (in_array($name, ['thin_naca4_fourier', 'lifting_line', 'vlm'], true)) {
                    $args[] = $n;
                }
                if (in_array($name, ['lifting_line', 'vlm'], true)) {
                    $args[] = array_fill(0, $n * ($n + 1), 0.0);
                }
        }
        $line = implode(' ', $r);
        try {
            $result = call($name, $small, $args);
            $values = $result->values;
            if ($name === 'hess_smith') {
                $values = [...$values, ...$result->extra['cp']];
            }
            Check::that($r[5] === '-', "expected error: {$line}");
            $y = $values[(int) $r[4]] ?? NAN;
            $o = (float) $r[6];
            $bound = (float) $r[8] * ($small ? EPS32 : EPS64) * (float) $r[7];
            Check::that(abs($y - $o) <= $bound, "route O {$line} actual={$y}");
            if ($r[9] !== '-') {
                $x = (float) $r[9];
                Check::that(abs($y - $x) <= $bound + abs($x - $o), "route X {$line}");
            }
        } catch (AeroBasicException $e) {
            Check::that($e->kind->name === explode(':', $r[5])[0], "error {$line} actual={$e->getMessage()}");
        }
        $tested[$name] = true;
        $count++;
    }
}
foreach (rows(repoRoot() . '/tests/fixtures/x38_boundary_layer.tsv') as $r) {
    $o = (float) $r[3];
    foreach ([false, true] as $small) {
        $y = call($r[0], $small, array_map('number', explode(',', $r[2])))->values[0];
        Check::that(abs($y - $o) <= ($small ? 1e-4 : 1e-12) * abs($o), "boundary layer {$r[0]} {$r[1]}");
        $tested[$r[0]] = true;
        $count++;
    }
}
foreach (['naca5_reflexed', 'naca6'] as $file) {
    foreach (rows(repoRoot() . "/tests/data/{$file}.tsv") as $r) {
        foreach ([false, true] as $small) {
            $args = [];
            foreach (explode(',', $r[2]) as $i => $s) {
                $args[] = ($i === 0 && str_starts_with($r[0], 'naca5_reflex')) ? (int) $s : (float) $s;
            }
            $values = call($r[0], $small, $args)->values;
            $want = (float) $r[4];
            $bound = (float) $r[5] * ($small ? EPS32 : EPS64) * max(0.01, abs($want));
            Check::that(abs($values[(int) $r[3]] - $want) <= $bound, "NACA family {$r[0]} {$r[2]}");
            $tested[$r[0]] = true;
            $count++;
        }
    }
}
foreach (rows(repoRoot() . '/tests/data/naca6_thickness.tsv') as $r) {
    [$family, $t, $x] = explode(',', $r[2]);
    $t = (float) $t / 100;
    $x = (float) $x / 100;
    $want = (float) $r[4];
    $tol = (float) $r[5] * 1e-5;
    Check::that(abs(AeroBasic::naca6Thickness((int) $family, $t, $x)->values[0] - $want) <= $tol, "naca6 thickness {$r[2]}");
    Check::that(abs(AeroBasic::naca6ThicknessF32((int) $family, $t, $x)->values[0] - $want) <= $tol + 1e-6, "naca6 thickness f32 {$r[2]}");
    $tested['naca6_thickness'] = true;
    $count++;
}
Check::that(AeroBasic::naca6ThicknessMax(64)->values[0] > 0.3 || AeroBasic::naca6ThicknessMax(64)->values[1] > 0.3, 'naca6 thickness max');
Check::that(AeroBasic::naca6LeadingEdgeRadius(63, 0.09)->values[0] > 0, 'naca6 radius');
Check::that(AeroBasic::naca6Surface(64, 0.12, 1.0, 0.4, 0.5)->values[1] > 0, 'naca6 surface');
foreach ([fn() => AeroBasic::naca6Thickness(62, 0.12, 0.5), fn() => AeroBasic::naca5ReflexConstants(210)] as $bad) {
    try {
        $bad();
        Check::that(false, 'an invalid family or designation was accepted');
    } catch (AeroBasicException $e) {
        Check::that($e->kind->name === 'InvalidInput', 'invalid family error');
    }
}

// The 12 direct C results of NativeComparisonTest.
$native = $argv[1] ?? '';
if ($native !== '' && is_file($native)) {
    $lines = [];
    exec(escapeshellarg($native), $lines, $status);
    Check::that($status === 0 && count($lines) === 12, 'the C reference program has 12 rows');
    foreach ($lines as $row) {
        [$label, $text] = explode(' ', $row);
        $small = str_ends_with($label, '_f32');
        $name = str_replace('_f32', '', $label);
        $args = match ($name) {
            'thwaites_theta' => [[0.0, 0.25, 0.5, 1.0], [5.0, 5.0, 5.0, 5.0], 1e-5],
            'thwaites_lambda' => [0.001, 1e-5, 0.1],
            default => [0.02],
        };
        $y = call($name, $small, $args)->values[0];
        Check::that($y === (float) $text, "direct C result {$row}: {$y}");
        $tested[$name] = true;
        $count++;
    }
} else {
    echo "replay: no C reference program given, the 12 direct C rows were not compared\n";
}
// Functions with no replay data are named here. This is not a failure.
$source = file_get_contents(dirname(__DIR__) . '/src/AeroBasic.php') ?: '';
preg_match_all('/public static function (\w+)\(/', $source, $m);
$none = [];
foreach ($m[1] as $method) {
    $short = strtolower(preg_replace('/([A-Z])/', '_$1', $method) ?? '');
    $short = preg_replace('/(_propagate)?(_f32)?(_u)?$/', '', $short) ?? $short;
    $key = str_replace('_', '', $short);
    $hit = false;
    foreach (array_keys($tested) as $t) {
        $hit = $hit || str_replace('_', '', $t) === $key;
    }
    if (!$hit) {
        $none[$short] = true;
    }
}
echo 'replay: no replay data for ' . count($none) . ' functions (reason: the Java replay has no row for them): '
    . implode(', ', array_keys($none)) . "\n";
Check::finish("replay ({$count} rows)");
