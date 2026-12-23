// Expanded wing references are read in place; expected values are never copied.
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { test } from 'node:test';
import { load } from '../js/aero-basic.js';
const path = process.env.RICEMATH_AERO_BASIC_WASM ?? 'target/wasm32-unknown-unknown/release/ricemath_aero_basic_wasm.wasm';
const m = await load(await readFile(path));
const rows = async (name) => (await readFile(`tests/data/${name}.tsv`, 'utf8')).trim().split('\n').filter((l) => !l.startsWith('#') && !l.startsWith('function')).map((l) => l.split('\t'));
for (const precision of ['f64', 'f32']) {
  test(`full-span references ${precision}`, async () => {
    let count = 0;
    for (const f of await rows('lifting_line_general')) {
      if (f[0] !== 'lifting_line_general') continue;
      const a = f[3].split(',').map(Number);
      const v = m[precision].liftingLineGeneral(a[0], a[1], a[2], a.slice(4));
      const got = [v.CL, v.CDi, v.Cl][Number(f[4])];
      const want = Number(f[5]);
      const bound = Number(f[7]) * (precision === 'f32' ? 2 ** -23 : Number.EPSILON) * Math.max(0.01, Math.abs(want));
      assert.ok(Math.abs(got - want) <= bound, f.join('\t'));
      count += 1;
    }
    assert.ok(count > 0);
  });
  test(`lattice references ${precision}`, async () => {
    for (const f of await rows('vlm_general')) {
      if (precision === 'f32' && f[1] === 'converge_16') continue;
      const a = f[2].split(',');
      const v = m[precision].vlmGeneral(...a.slice(0,4).map(Number), Number(a[5]), Number(a[6]), a[7] === 'cosine' ? 1 : 0, Number(a[4]), Number(a[8]), Number(a[9]), a[10] === '-' ? [] : a[10].split(';').map(Number));
      const want = Number(f[4]); const got = [v.CL, v.CDi, v.CM][Number(f[3])];
      assert.ok(Math.abs(got-want) < (precision === 'f32' ? 2e-3 : 1e-10)*Math.max(1e-3,Math.abs(want)), f.join('\t'));
    }
  });
  test(`invalid general inputs ${precision}`, () => {
    assert.throws(() => m[precision].liftingLineGeneral(0,1,6,[0.1]), /aspect_ratio/);
    assert.throws(() => m[precision].vlmGeneral(8,1,0,0.1,3,1), /strips/);
  });
}

for (const precision of ['f64', 'f32']) {
  test(`NACA family references ${precision}`, async () => {
    let count = 0;
    for (const name of ['naca5_reflexed', 'naca6']) {
      for (const f of await rows(name)) {
        const args = f[2].split(',').map(Number);
        if (f[0] === 'naca5_reflex_surface') args.push(f[1] === 'closed' ? 1 : 0);
        const values = m[precision].call(f[0], args);
        const want = Number(f[4]);
        const bound = Number(f[5]) * (precision === 'f32' ? 2 ** -23 : Number.EPSILON) * Math.max(0.01, Math.abs(want));
        assert.ok(Math.abs(values[Number(f[3])] - want) <= bound, f.join('\t'));
        count += 1;
      }
    }
    assert.ok(count > 300);
  });
  test(`invalid NACA family inputs ${precision}`, () => {
    const f = m[precision];
    for (const d of [210, -1, 221.5, NaN, Infinity, 65536]) {
      assert.throws(() => f.naca5ReflexConstants(d), /designation/);
    }
    assert.throws(() => f.naca5ReflexCamber(221, 0, 0.5), /design_cl/);
    assert.throws(() => f.naca5ReflexSurface(221, 0.3, 0, 0.5, 0), /t/);
    assert.throws(() => f.naca6MeanLine(0.5, 0.3, 0), /x/);
    assert.throws(() => f.naca6MeanLineGH(1), /a/);
  });
}
