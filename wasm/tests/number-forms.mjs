// Tests the forms nameF32, nameRatio and nameI64 of the JavaScript package against
// docs/number-forms.tsv: the coverage (each form of the list is there, or the page says why not),
// one call with the example of the list for each form, and the edge cases.
// Usage: node --test wasm/tests/number-forms.mjs
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { test } from 'node:test';
import { load } from '../js/aero-basic.js';
import { FORMS } from '../js/number-forms.js';

const path = process.env.RICEMATH_AERO_BASIC_WASM ?? 'target/wasm32-unknown-unknown/release/ricemath_aero_basic_wasm.wasm';
const m = await load(await readFile(path));
const readme = await readFile(new URL('../js/README.md', import.meta.url), 'utf8');
const lines = (await readFile(new URL('../../docs/number-forms.tsv', import.meta.url), 'utf8')).trim().split('\n');
const head = lines[0].split('\t');
const rows = lines.slice(1).map((l) => Object.fromEntries(l.split('\t').map((v, i) => [head[i], v])));
const table = new Map(FORMS.map((f) => [f[1], f]));
const inModule = rows.filter((r) => m.functionNames.includes(r.function));

/** The arguments of an example made of plain numbers, or null for a list example. @param {string} text */
const WORDS = { 'TrailingEdge::Open': 0, 'TrailingEdge::Closed': 1, 'Naca6Family::S63': 63, 'Naca6Family::S64': 64, 'Naca6Family::S65': 65, 'Naca6Family::S66': 66 };
/** One argument of an example: a number, a name of an enum or a quotient. @param {string} v */
const one = (v) => {
  const [a, b] = v.trim().split('/').map((x) => x.trim());
  const value = (x) => WORDS[x] ?? Number(x.replace(/_f64$/, '').replaceAll('_', ''));
  return b === undefined ? value(a) : value(a) / value(b);
};
const scalars = (text) => (text.trim() === '' || /[&[(]/.test(text) ? null : text.split(',').map(one));
/** All numbers of a result, in order. @param {unknown} v @returns {number[]} */
const numbers = (v) => (typeof v === 'number' ? [v] : Object.values(/** @type {object} */ (v)).flatMap(numbers));
/** The result of a call, or the word `error`. @param {() => unknown} f */
const outcome = (f) => { try { return f(); } catch (e) { assert.equal(e.name, 'AeroBasicError'); return 'error'; } };
const close = (a, b) => Math.abs(a - b) <= 1e-9 * Math.max(1, Math.abs(b));

test('each form of the list is there, or the page says why not', () => {
  assert.ok(inModule.length > 70);
  for (const r of inModule) {
    const f = table.get(r.function);
    assert.ok(f, `${r.function} has no row in number-forms.js`);
    assert.equal(f[2] !== null, r.f32 !== '-', `${r.function}: F32`);
    const listed = f[5] === '' || readme.includes(`\`${f[0]}\``);
    if (r.ratio !== '-' && f[3] === null) assert.ok(listed && readme.includes(f[0]), `${r.function}: Ratio is missing and the page is silent`);
    if (r.integer === 'yes' && f[4] === null) assert.ok(listed && readme.includes(f[0]), `${r.function}: I64 is missing and the page is silent`);
    for (const name of f.slice(2, 5)) if (name !== null) assert.equal(typeof m.f64[name], 'function', name);
  }
});

test('the F32, Ratio and I64 forms give the result of the plain function', () => {
  let calls = 0;
  for (const r of inModule) {
    const args = scalars(r.example);
    const f = table.get(r.function);
    if (args === null || f === undefined) continue;
    const [member, , f32, ratio, int, kinds] = f;
    const plain = (xs) => outcome(() => m.f64[member](...xs));
    if (f32 !== null) {
      const want = outcome(() => m.f32[member](...args));
      const got = outcome(() => m.f64[f32](...args));
      assert.deepEqual(got, want, f32);
      if (got !== 'error') for (const v of numbers(got)) assert.equal(Math.fround(v), v, f32);
      calls += 1;
    }
    const wide = (x) => ({ num: BigInt(Math.round(x * 1000)), den: 1000n });
    if (ratio !== null) {
      const input = args.map((x, i) => (kinds[i] === 'r' ? wide(x) : x));
      const want = plain(args.map((x, i) => (kinds[i] === 'r' ? Number(wide(x).num) / 1000 : x)));
      const got = outcome(() => m.f64[ratio](...input));
      check(got, want, ratio);
      calls += 1;
    }
    if (int !== null) {
      const input = args.map((x, i) => (kinds[i] === 'r' ? BigInt(Math.round(x)) : x));
      const want = plain(args.map((x, i) => (kinds[i] === 'r' ? Math.round(x) : x)));
      const got = outcome(() => m.f64[int](...input));
      check(got, want, int);
      calls += 1;
    }
  }
  assert.ok(calls > 200, `only ${calls} calls`);
});

/** An exact result is near the plain result; another result is equal to it. */
function check(got, want, name) {
  if (want === 'error' || got === 'error') return assert.equal(got === 'error', want === 'error', name);
  if (typeof got === 'object' && 'num' in got) return assert.ok(close(Number(got.num) / Number(got.den), want), name);
  return assert.deepEqual(got, want, name);
}

test('2^53 + 1 is an error in a rounded ratio form and exact in an exact one', () => {
  const big = 2n ** 53n + 1n;
  assert.throws(() => m.f64.impactPressureRatio({ num: big, den: 1n }, 26436n), { name: 'AeroBasicError' });
  assert.throws(() => m.f64.impactPressureI64(big, 26436n), { name: 'AeroBasicError' });
  const exact = m.f64.knotsToMsRatio(big);
  assert.equal(exact.num * 3600n, big * 1852n * exact.den);
});

test('a denominator of 0 and a bigint above 64 bits are errors', () => {
  assert.throws(() => m.f64.impactPressureRatio({ num: 1n, den: 0n }, 26436n), { name: 'AeroBasicError' });
  assert.throws(() => m.f64.knotsToMsRatio({ num: 1n, den: 0n }), { name: 'AeroBasicError' });
  for (const v of [2n ** 63n, -(2n ** 63n) - 1n, 2n ** 64n]) {
    assert.throws(() => m.f64.knotsToMsRatio(v), { name: 'AeroBasicError' });
    assert.throws(() => m.f64.knotsToMsI64(v), { name: 'AeroBasicError' });
  }
  assert.throws(() => m.f64.knotsToMsRatio(1.5), { name: 'AeroBasicError' });
  assert.throws(() => m.f64.knotsToMsRatio(), { name: 'AeroBasicError' });
});

test('mixed bigint and ratio input, and a value above the range of f32', () => {
  assert.deepEqual(m.f64.naca4ThicknessRatio({ num: 3n, den: 25n }, { num: 3n, den: 10n }, 0), m.f64.naca4Thickness(0.12, 0.3, 0));
  assert.equal(typeof m.f64.impactPressureRatio(1n, { num: 26436n, den: 1n }), 'number');
  assert.throws(() => m.f64.impactPressureF32(1e39, 26436), { name: 'AeroBasicError' });
  assert.equal(m.f64.knotsToMsF32(10.1), Math.fround(m.f32.knotsToMs(10.1)));
});
