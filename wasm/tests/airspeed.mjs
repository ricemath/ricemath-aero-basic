// Airspeed and viscosity members: the reference file of tests/fixtures replayed in place, and invalid inputs.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import { AeroBasicError, load } from '../js/aero-basic.js';

const wasm = process.argv[2] ?? new URL('../../target/wasm32-unknown-unknown/release/ricemath_aero_basic_wasm.wasm', import.meta.url).pathname;
const lib = await load(readFileSync(wasm));
const member = (/** @type {string} */ name) => name.replace(/_([a-z0-9])/gu, (_, c) => c.toUpperCase());

test('every row of the reference file agrees with the member to a relative 1e-12', () => {
  const rows = readFileSync(new URL('../../tests/fixtures/airspeed.tsv', import.meta.url), 'utf8').split('\n')
    .filter((l) => l !== '' && !l.startsWith('#') && !l.startsWith('function\t'));
  for (const row of rows) {
    const [name, , args, value] = row.split('\t');
    const want = Number(value);
    const got = lib.f64[member(name)](...args.split(',').map(Number));
    assert.ok(Math.abs(got - want) <= 1e-12 * Math.abs(want) + 1e-300, `${name}(${args}): ${got} vs ${want}`);
  }
  assert.ok(rows.length > 1000);
});

test('an invalid input throws an AeroBasicError that names the input, in both precisions', () => {
  for (const type of /** @type {const} */ (['f64', 'f32'])) {
    const f = lib[type];
    assert.throws(() => f.impactPressure(0.5, -1), (e) => e instanceof AeroBasicError && (e.status & 255) === 1 && e.input === 'static_pressure');
    assert.throws(() => f.sutherlandViscosity(288.15, 1.7e-5, 273.15, -1), (e) => e instanceof AeroBasicError && e.input === 's');
    assert.throws(() => f.machFromImpactPressure(1e9, 101325), AeroBasicError);
    assert.throws(() => f.impactPressure(0.5), AeroBasicError);
  }
});

test('the named members equal call by name', () => {
  assert.deepEqual([lib.f64.knotsToMs(100)], lib.f64.call('knots_to_ms', [100]));
  assert.deepEqual([lib.f32.reynoldsNumber(1.2, 50, 2, 1.8e-5)], lib.f32.call('reynolds_number', [1.2, 50, 2, 1.8e-5]));
});
