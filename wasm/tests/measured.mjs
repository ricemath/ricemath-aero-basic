// Measured JavaScript calls: records, mixed numbers, reference rows, errors and warnings.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import { load } from '../js/aero-basic.js';

const wasm = process.argv[2] ?? new URL('../../target/wasm32-unknown-unknown/release/ricemath_aero_basic_wasm.wasm', import.meta.url).pathname;
const lib = await load(readFileSync(wasm));
const f = lib.f64;
const member = (name) => (name === 'naca6_mean_line_g_h' ? 'naca6MeanLineGH' : name.replace(/_([a-z0-9])/gu, (_, c) => c.toUpperCase()));
const META = new Set(['warnings', 'unavailable']);
const near = (a, b, tol) => Math.abs(a - b) <= tol * Math.max(1, Math.abs(b));

test('plain calls stay unchanged', () => {
  assert.equal(typeof f.thwaitesLCb(0.03), 'number');
  assert.throws(() => f.thwaitesLCb(5), /invalid_input/u);
  assert.throws(() => f.thwaitesLCb(), /takes 1 arguments/u);
});

test('measured calls match the reference file', () => {
  const rows = readFileSync(new URL('../../tests/data/uncertain_reference.tsv', import.meta.url), 'utf8').trim().split('\n');
  let checked = 0;
  for (const row of rows) {
    const [name, out, vals, sds, expected, sd] = row.split('\t');
    const g = f[member(name ?? '')];
    if (g === undefined) continue;
    const v = vals.split(',').map(Number);
    const s = sds.split(',').map(Number);
    const r = g(...v.map((value, i) => ({ value, stdDev: s[i] })));
    const plain = g(...v);
    const key = Object.keys(r).filter((k) => !META.has(k))[Number(out)];
    const o = typeof plain === 'number' ? r : r[key];
    const nominal = typeof plain === 'number' ? plain : plain[key];
    assert.equal(o.value, nominal, `${name} nominal bits`);
    assert.ok(near(o.stdDev, Number(sd), 1e-9), `${name} ${out} stdDev ${o.stdDev} vs ${sd}`);
    expected.split(',').forEach((x, i) => assert.ok(near(o.gradient[i], Number(x), 1e-8), `${name} gradient ${i}`));
    checked += 1;
  }
  assert.ok(checked > 20, `checked ${checked}`);
});

test('exact inputs give zero deviation and mixed inputs work', () => {
  const r = f.naca4Camber({ value: 0.02, stdDev: 0 }, 0.4, 0.3);
  assert.equal(r.yc.stdDev, 0);
  assert.equal(r.yc.value, f.naca4Camber(0.02, 0.4, 0.3).yc);
  const m = f.naca4Camber({ value: 0.02, stdDev: 0.001 }, 0.4, 0.3);
  assert.ok(m.yc.stdDev > 0);
  assert.equal(m.yc.gradient.length, 3);
});

test('invalid measured inputs', () => {
  for (const bad of [-1, Infinity, NaN]) assert.throws(() => f.thwaitesLCb({ value: 0.03, stdDev: bad }), (e) => e.input === 'stdDev');
  class Uncertain {}
  const u = new Uncertain();
  u.value = 0.03;
  assert.throws(() => f.thwaitesLCb(u), /correlations/u);
  assert.throws(() => f.thwaitesLCb({ value: 5, stdDev: 0.01 }), (e) => e.code === 'invalid_input' && e.input === 'lambda');
  assert.throws(() => f.naca4Thickness(0.12, 0.3, { value: 0, stdDev: 0 }), (e) => e.input === 'te');
});

test('near limit warns in the result and the console', () => {
  const seen = [];
  const original = console.warn;
  console.warn = (m) => seen.push(m);
  try {
    const r = f.thwaitesLCb({ value: 0.099, stdDev: 0.004 });
    assert.ok(r.warnings.some((w) => w.kind === 'near_limit' && w.input === 'lambda'));
    assert.ok(seen.some((m) => m.includes('near_limit') && m.includes('lambda')));
    assert.equal(r.value, f.thwaitesLCb(0.099));
  } finally {
    console.warn = original;
  }
});

test('a corner keeps a finite result with the gradient of the chosen side', () => {
  const r = f.naca4Camber(0.02, { value: 0.4, stdDev: 0.01 }, { value: 0.4, stdDev: 0.001 });
  assert.ok(r.warnings.some((w) => w.kind === 'near_limit'));
  assert.ok(Number.isFinite(r.slope.stdDev) && r.slope.gradient.every(Number.isFinite));
  const zero = f.naca4Camber(0.02, { value: 0.4, stdDev: 0 }, { value: 0.4, stdDev: 0 });
  assert.equal(zero.slope.stdDev, 0);
  assert.ok(Number.isFinite(zero.yc.value));
});

test('losing every output throws unavailable', () => {
  for (const call of [() => f.headH1Cb({ value: 1.6, stdDev: 0.01 }), () => f.naca4Thickness(0.12, { value: 0, stdDev: 0.001 }, 0)]) {
    assert.throws(call, (e) => e.code === 'unavailable' && e.reason.length > 0);
  }
});

test('a seam gives a corner warning or an unavailable output, never a silent value', () => {
  const r = f.naca4Camber(0.02, { value: 0.4, stdDev: 0.01 }, { value: 0.4, stdDev: 0.001 });
  assert.equal(typeof r.unavailable, 'object');
  assert.ok(r.warnings.length > 0 || Object.keys(r.unavailable).length > 0);
});

test('airspeed measured calls match finite differences and keep the plain value', () => {
  const sdOf = (plain, x, sd) => {
    let v = 0;
    x.forEach((xi, i) => {
      const h = 1e-6 * Math.abs(xi);
      const a = [...x];
      const b = [...x];
      a[i] += h;
      b[i] -= h;
      const g = (plain(...a) - plain(...b)) / (2 * h);
      v += (g * sd[i]) ** 2;
    });
    return Math.sqrt(v);
  };
  const cases = [
    ['machFromImpactPressure', [13861.45, 26436], [30, 40]],
    ['casFromMach', [0.8, 26436], [0.01, 50]],
    ['casFromMach', [1.5, 30000], [0.01, 50]],
    ['tasFromCas', [150, 26436, 223.15], [1, 100, 1]],
    ['totalTemperature', [223.15, 0.8, 0.9], [0.5, 0.01, 0.02]],
  ];
  for (const [name, x, sd] of cases) {
    const r = f[name](...x.map((value, i) => ({ value, stdDev: sd[i] })));
    assert.equal(r.value, f[name](...x), `${name} nominal bits`);
    assert.ok(near(r.stdDev, sdOf(f[name], x, sd), 1e-6), `${name} stdDev ${r.stdDev}`);
  }
  assert.throws(() => f.machFromImpactPressure({ value: 0, stdDev: 1 }, { value: 26436, stdDev: 1 }), /unavailable/u);
  assert.throws(() => f.machFromImpactPressure({ value: -1, stdDev: 1 }, { value: 26436, stdDev: 1 }), /invalid_input/u);
});
