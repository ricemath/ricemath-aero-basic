import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { test } from "node:test";
import { load } from "../../wasm/js/aero-basic.js";
import { setEngine } from "../src/engine.ts";
import * as air from "../src/functions_air.ts";
import * as plain from "../src/functions.ts";
import * as uncertain from "../src/functions_u.ts";

const path = process.env.RICEMATH_AERO_BASIC_WASM;
assert.ok(path, "RICEMATH_AERO_BASIC_WASM must name the wasm module");
setEngine(await load(readFileSync(path)));

type Fn = (...a: number[]) => unknown;
const plainFns = { ...plain, ...air } as unknown as Record<string, Fn>;
const uncertainFns = uncertain as unknown as Record<string, Fn>;

function pick(table: Record<string, Fn>, name: string): Fn {
  const f = table[name];
  if (f === undefined) {
    throw new Error(`missing function ${name}`);
  }
  return f;
}
const near = (a: number, b: number, tol: number): boolean =>
  Math.abs(a - b) <= tol * Math.max(1, Math.abs(b));
const reference = readFileSync(
  join(import.meta.dirname, "../../tests/data/uncertain_reference.tsv"),
  "utf8",
)
  .trim()
  .split("\n");

await test("the _U functions agree with the reference table in value and std_dev", (): void => {
  let checked = 0;
  for (const line of reference) {
    const [name = "", out = "0", vals = "", sds = "", , sd = ""] = line.split("\t");
    const [base = "", exact] = name.split(":");
    const fn = uncertainFns[`${base}_u`];
    if (fn === undefined) continue;
    const v = vals.split(",").map(Number);
    const s = sds.split(",").map(Number);
    const tail = exact === undefined ? [] : [Number(exact)];
    const rows = fn(...v, ...tail, ...s) as number[][];
    const plainFn = plainFns[base];
    assert.ok(plainFn, `${name} has a plain function`);
    const plainResult = plainFn(...v, ...tail);
    const nominal =
      typeof plainResult === "number" ? [plainResult] : (plainResult as number[][])[0];
    const row = rows[Number(out)];
    assert.ok(row && nominal, `${name} has row ${out}`);
    assert.equal(row[0], nominal[Number(out)], `${name} value bits`);
    assert.ok(near(Number(row[1]), Number(sd), 1e-9), `${name} ${out} std_dev`);
    checked += 1;
  }
  assert.ok(checked > 30, `checked ${String(checked)}`);
});

await test("an empty standard deviation cell counts as 0 and gives std_dev 0", (): void => {
  const empty = uncertain.naca4_thickness_u(0.12, 0.3, 0, undefined as never, "" as never);
  assert.deepEqual(empty, [[plain.naca4_thickness(0.12, 0.3, 0), 0, ""]]);
});

await test("a bad std_dev is refused with #NUM! and the name std_dev", (): void => {
  for (const bad of [-1, Infinity, NaN]) {
    assert.throws((): unknown => uncertain.thwaites_l_cb_u(0.03, bad), /#NUM!.*std_dev/);
  }
  assert.throws((): unknown => uncertain.thwaites_l_cb_u(5, 0.01), /#NUM!.*lambda/);
});

await test("a near limit input gives the result and a named warning in the note", (): void => {
  const [row] = uncertain.naca4_thickness_u(0.12, 0.999, 0, 0, 0.01);
  assert.ok(row);
  assert.equal(row[0], plain.naca4_thickness(0.12, 0.999, 0));
  assert.equal(row[2], "near_limit: x");
  const exact = uncertain.naca4_thickness_u(0.12, 0.3, 0, 0, 0)[0];
  assert.ok(exact);
  assert.equal(exact[1], 0);
  assert.equal(exact[2], "");
});

await test("a multi-output function gives one row for each output", (): void => {
  const rows = uncertain.naca4_surface_u(0.02, 0.4, 0.12, 0.3, 0, 0.001, 0, 0, 0);
  assert.equal(rows.length, 4);
  assert.ok(rows.every((r) => r.length === 3));
});

await test("the airspeed _U functions give value, std_dev and note, and refuse bad input", (): void => {
  const cases: [string, number[], number[]][] = [
    ["mach_from_impact_pressure", [13861.45, 26436], [30, 40]],
    ["cas_from_mach", [0.8, 26436], [0.01, 50]],
    ["tas_from_cas", [150, 26436, 223.15], [1, 100, 1]],
    ["total_temperature", [223.15, 0.8, 0.9], [0.5, 0.01, 0.02]],
  ];
  for (const [name, x, sd] of cases) {
    const rows = pick(uncertainFns, `${name}_u`)(...x, ...sd) as number[][];
    const nominal = pick(plainFns, name)(...x) as number;
    assert.equal(rows.at(0)?.at(0), nominal, `${name} value`);
    let variance = 0;
    x.forEach((xi, i) => {
      const h = 1e-6 * Math.abs(xi);
      const hi = x.map((v, j) => (j === i ? v + h : v));
      const lo = x.map((v, j) => (j === i ? v - h : v));
      const g =
        ((pick(plainFns, name)(...hi) as number) - (pick(plainFns, name)(...lo) as number)) /
        (2 * h);
      variance += (g * (sd[i] ?? 0)) ** 2;
    });
    assert.ok(near(rows.at(0)?.at(1) ?? NaN, Math.sqrt(variance), 1e-6), `${name} std_dev`);
  }
  assert.throws(() => pick(uncertainFns, "mach_from_impact_pressure_u")(-1, 26436, 1, 1));
});
