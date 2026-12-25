import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { test } from "node:test";
import { load } from "../../wasm/js/aero-basic.js";
import { setEngine } from "../src/engine.ts";
import * as air from "../src/functions_air.ts";

const path = process.env.RICEMATH_AERO_BASIC_WASM;
assert.ok(path, "RICEMATH_AERO_BASIC_WASM must name the wasm module");
setEngine(await load(await readFile(path)));
const table = air as unknown as Record<string, (...args: number[]) => number>;

await test("every row of the reference file agrees with the formula to a relative 1e-12", async (): Promise<void> => {
  const text = await readFile("tests/fixtures/airspeed.tsv", "utf8");
  let rows = 0;
  for (const line of text.split("\n")) {
    if (line === "" || line.startsWith("#") || line.startsWith("function\t")) continue;
    const [name = "", , args = "", value = ""] = line.split("\t");
    const got = table[name]?.(...args.split(",").map(Number));
    const want = Number(value);
    assert.ok(got !== undefined, `${name} is missing`);
    assert.ok(
      Math.abs(got - want) <= 1e-12 * Math.abs(want) + 1e-300,
      `${name}(${args}): ${String(got)} vs ${value}`,
    );
    rows += 1;
  }
  assert.ok(rows > 1000);
});

await test("an invalid input gives #NUM! and names the input", (): void => {
  assert.throws((): unknown => air.impact_pressure(0.5, -1), /#NUM!.*static_pressure/);
  assert.throws((): unknown => air.sutherland_viscosity(288.15, 1.7e-5, 273.15, -1), /#NUM!.*s\b/);
  assert.throws((): unknown => air.cas_from_mach(0.5, 95000, "furlong"), /#NUM!.*unit/);
});

await test("the unit text converts speeds with exact factors and defaults to m/s", (): void => {
  const ms = air.cas_from_mach(0.5, 95000);
  assert.equal(air.cas_from_mach(0.5, 95000, "m/s"), ms);
  assert.equal(air.cas_from_mach(0.5, 95000, "kt"), (ms * 3600) / 1852);
  assert.equal(air.cas_from_mach(0.5, 95000, "km/h"), ms * 3.6);
  assert.equal(air.cas_from_mach(0.5, 95000, "mph"), ms / 0.44704);
  assert.equal(air.mach_from_cas((ms * 3600) / 1852, 95000, "kt"), air.mach_from_cas(ms, 95000));
  assert.equal(
    air.dynamic_pressure_from_tas(36, 1.2, "km/h"),
    air.dynamic_pressure_from_tas(10, 1.2),
  );
});
