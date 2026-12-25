import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { test } from "node:test";
import { load } from "../../wasm/js/aero-basic.js";
import { call, setEngine, setErrorFactory } from "../src/engine.ts";
import * as air from "../src/functions_air.ts";

const path = process.env.RICEMATH_AERO_BASIC_WASM;
assert.ok(path, "RICEMATH_AERO_BASIC_WASM must name the wasm module");
setEngine(await load(await readFile(path)));
setErrorFactory((code, message) => new Error(`${code}: ${message}`));
const fns = air as unknown as Record<string, (...x: (number | string)[]) => number>;
const close = (got: number, want: number, rel: number): boolean =>
  Math.abs(got - want) <= rel * Math.abs(want) + 1e-300;

await test("the Excel functions replay tests/fixtures/airspeed.tsv with the bound of the Rust test", async (): Promise<void> => {
  const text = await readFile("tests/fixtures/airspeed.tsv", "utf8");
  let rows = 0;
  for (const line of text.split("\n")) {
    if (line === "" || line.startsWith("#") || line.startsWith("function")) continue;
    const [name = "", , args = "", value = ""] = line.split("\t");
    const got = fns[name]?.(...args.split(",").map(Number));
    assert.ok(got !== undefined && close(got, Number(value), 1e-12), line);
    rows += 1;
  }
  assert.ok(rows > 1000);
});

await test("an invalid input gives an Excel error", (): void => {
  assert.throws(() => air.impact_pressure(-1, 101325), /#NUM!/);
  assert.throws(() => air.sutherland_viscosity(-1, 1.716e-5, 273.15, 110.4), /#NUM!/);
});

await test("a speed form converts the unit text and an unknown text gives an error", (): void => {
  const units: [string, number][] = [
    ["kt", 1852 / 3600],
    ["m/s", 1],
    ["km/h", 1 / 3.6],
    ["mph", 0.44704],
  ];
  for (const [unit, ms] of units) {
    assert.ok(
      close(air.mach_from_cas(150, 26436, unit), air.mach_from_cas(150 * ms, 26436), 1e-12),
    );
    assert.ok(
      close(air.cas_from_mach(0.8, 26436, unit), air.cas_from_mach(0.8, 26436) / ms, 1e-12),
    );
    assert.ok(
      close(
        air.tas_from_cas(100, 26436, 223.15, unit),
        air.tas_from_cas(100 * ms, 26436, 223.15) / ms,
        1e-12,
      ),
    );
  }
  assert.equal(air.cas_from_mach(0.8, 26436, ""), air.cas_from_mach(0.8, 26436));
  assert.throws(() => air.cas_from_mach(0.8, 26436, "furlong"), /#NUM!/);
});

await test("an exception in a callback stays inside the call and the caller gets an error", (): void => {
  assert.throws(() => call(() => air.impact_pressure(Number.NaN, 1)), /#NUM!/);
  assert.throws(
    () =>
      call(() => {
        throw new RangeError("callback");
      }),
    RangeError,
  );
});

await test("each example of docs/excel.md gives its value", async (): Promise<void> => {
  const doc = await readFile("docs/excel.md", "utf8");
  let seen = 0;
  for (const m of doc.matchAll(/`=AEROBASIC\.(\w+)\(([^`]*)\)` gives `(-?[\d.]+)`/g)) {
    const [, id = "", args = "", value = ""] = m;
    const fn = fns[id.toLowerCase()];
    if (fn === undefined) continue;
    const given = args
      .split(",")
      .map((a) => (a.includes('"') ? a.trim().replaceAll('"', "") : Number(a)));
    assert.ok(
      Math.abs(fn(...given) - Number(value)) < 1e-9 * Math.max(1, Math.abs(Number(value))),
      id,
    );
    seen += 1;
  }
  assert.equal(seen, 35);
});
