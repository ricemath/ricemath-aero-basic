import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { test } from "node:test";
import { AeroBasicError, load, STATUS } from "../../wasm/js/aero-basic.js";
import { call, engine, setEngine, setErrorFactory } from "../src/engine.ts";
import { solve_dense, naca4_thickness, naca4_camber, naca4_surface } from "../src/functions.ts";

await test("engine requires initialization", (): void => {
  assert.throws((): unknown => engine(), /engine/i);
});
const path = process.env.RICEMATH_AERO_BASIC_WASM;
assert.ok(path, "RICEMATH_AERO_BASIC_WASM must name the wasm module");
const loaded = await load(await readFile(path));
setEngine(loaded);

await test("all four functions preserve f64 bits and Excel result shapes", (): void => {
  const a = [
    [2, 1, 3],
    [1, 3, 5],
  ];
  assert.deepEqual(
    solve_dense(a, 2),
    loaded.f64.solveDense(a.flat()).map((x: number): number[] => [x]),
  );
  for (const te of [0, 1] as const) {
    for (const x of [0, 1e-30, 0.3, 0.4, 1]) {
      assert.equal(naca4_thickness(0.12, x, te), loaded.f64.naca4Thickness(0.12, x, te));
      const { yc, slope } = loaded.f64.naca4Camber(0.02, 0.4, x);
      assert.deepEqual(naca4_camber(0.02, 0.4, x), [[yc, slope]]);
      const { xu, yu, xl, yl } = loaded.f64.naca4Surface(0.02, 0.4, 0.12, x, te);
      assert.deepEqual(naca4_surface(0.02, 0.4, 0.12, x, te), [[xu, yu, xl, yl]]);
    }
  }
});

await test("invalid inputs name their argument in #NUM!", (): void => {
  assert.throws((): unknown => naca4_thickness(0, 0.3, 0), /#NUM!.*t/);
  for (const n of [0, -1, 1.5, NaN, Infinity, 2 ** 53]) {
    assert.throws((): unknown => solve_dense([[1, 2]], n), /#NUM!.*n/);
  }
  assert.throws((): unknown => solve_dense([[1, 2], [3]], 2), /#NUM!.*a/);
  for (const te of [-1, 0.5, 2, NaN, Infinity]) {
    assert.throws((): unknown => naca4_surface(0, 0, 0.12, 0.3, te), /#NUM!.*te/);
  }
});

await test("error mapping preserves other exceptions and supports the Office factory", (): void => {
  const original = new Error("original");
  assert.throws(
    (): unknown =>
      call((): never => {
        throw original;
      }),
    (e: unknown): boolean => e === original,
  );
  for (const [kind, code] of [
    [STATUS.INVALID_INPUT, "#NUM!"],
    [STATUS.NOT_FINITE, "#NUM!"],
    [STATUS.SINGULAR, "#VALUE!"],
  ] as const) {
    const mapped = new Error("Office error");
    setErrorFactory((actual: string, message: string): Error => {
      assert.equal(actual, code);
      assert.match(message, /input/);
      return mapped;
    });
    assert.throws(
      (): unknown =>
        call((): never => {
          throw new AeroBasicError(kind, "failure", "input", "reason");
        }),
      (e: unknown): boolean => e === mapped,
    );
  }
  setErrorFactory((code: string, message: string): Error => new Error(`${code}: ${message}`));
});
