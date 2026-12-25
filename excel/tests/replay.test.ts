import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { test } from "node:test";
import { load } from "../../wasm/js/aero-basic.js";
import { setEngine } from "../src/engine.ts";
import * as fns from "../src/functions.ts";
import * as air from "../src/functions_air.ts";
import { fromBits, readFixtureRows, readResults, toBits } from "./lib/fixtures.ts";

type Bound = (a: number[]) => number[][] | number;
const pairs = (flat: number[]): number[][] =>
  Array.from({ length: flat.length >> 1 }, (_, i) => flat.slice(2 * i, 2 * i + 2));

// Row arguments are in the module order; each entry maps them to one custom function.
const bound: Record<string, Bound> = {
  thwaites_theta: (a) => {
    const n = (a.length - 1) / 2;
    return fns.thwaites_theta([a.slice(1, 1 + n)], [a.slice(1 + n)], a[0] ?? NaN);
  },
  lifting_line_general: (a) =>
    fns.lifting_line_general(a[0] ?? NaN, a[1] ?? NaN, a[2] ?? NaN, [a.slice(3)]),
  vlm_general: (a) =>
    fns.vlm_general(
      a[0] ?? NaN,
      a[1] ?? NaN,
      a[2] ?? NaN,
      a[3] ?? NaN,
      a[4] ?? NaN,
      a[5] ?? NaN,
      a[6],
      a[7],
      a[8],
      a[9],
      [a.slice(10)],
    ),
  solve_dense: (a) => fns.solve_dense(rowsOf(a), rowsOf(a).length),
  hess_smith: (a) => fns.hess_smith(pairs(a.slice(1)), a[0] ?? NaN),
};
for (const name of `naca4_thickness naca4_camber naca4_surface naca4_thickness_max joukowski_point
  joukowski_lift joukowski_cp lifting_line elliptic_wing naca5_constants naca5_camber naca5_surface
  naca5_reflex_constants naca5_reflex_camber naca5_reflex_surface naca6_mean_line naca6_mean_line_g_h naca4_nodes thin_naca4 thin_naca4_fourier vlm thwaites_lambda thwaites_l_cb thwaites_h_cb kp_delta_star_ratio kp_theta_ratio kp_wall_shear_parameter head_h1_cb head_entrainment_f_cb ludwieg_tillmann_cf geopotential_altitude geometric_altitude pressure_altitude density_altitude prandtl_glauert cas_from_mach_at_altitude mach_from_cas_at_altitude tas_from_mach_at_altitude tas_from_cas_at_altitude cas_from_tas_at_altitude eas_from_cas_at_altitude dynamic_pressure_at_altitude`.split(
  /\s+/,
)) {
  const fn = (fns as Record<string, unknown>)[name] as (...x: number[]) => number[][] | number;
  bound[name] = (a): number[][] | number => fn(...a);
}
for (const [name, f] of Object.entries(air)) {
  bound[name] = (a): number => (f as (...x: number[]) => number)(...a);
}
function rowsOf(flat: number[]): number[][] {
  const n = Math.round((Math.sqrt(4 * flat.length + 1) - 1) / 2);
  return Array.from({ length: n }, (_, i) => flat.slice(i * (n + 1), (i + 1) * (n + 1)));
}

bound.standard_atmosphere = (a): number[][] => fns.standard_atmosphere(a[0] ?? NaN);

const wasmPath = process.env.RICEMATH_AERO_BASIC_WASM;
const resultsPath = process.env.RICEMATH_AERO_BASIC_RESULTS;
await test("the results file is named", (): void => {
  assert.ok(resultsPath, "RICEMATH_AERO_BASIC_RESULTS must name the fixture results file");
  assert.ok(wasmPath, "RICEMATH_AERO_BASIC_WASM must name the wasm module");
});
assert.ok(resultsPath && wasmPath);
const results = await readResults(resultsPath);
const loaded = await load(await readFile(wasmPath));
setEngine(loaded);

await test("every f64 member of the wrapper has one custom function", (): void => {
  const members = Object.keys(loaded.f64).filter((name) => name !== "call");
  for (const member of members) {
    const name = member.replace(/[A-Z]/g, (c) => `_${c.toLowerCase()}`);
    assert.equal(
      typeof ({ ...fns, ...air } as Record<string, unknown>)[name],
      "function",
      `missing ${member}`,
    );
    assert.ok(bound[name], `replay does not bind member ${member}`);
  }
});

await test("the fixture files have 1448 rows each", async (): Promise<void> => {
  for (const file of ["cases.tsv", "cases_f32.tsv"]) {
    assert.equal((await readFixtureRows(`tests/fixtures/${file}`)).length, 1448, file);
  }
});

await test("every f64 R line gives the same bits or the mapped Excel error", (): void => {
  const { lines, end } = results;
  assert.equal(end, lines.length, "END count");
  const seen = new Set<string>();
  let replayed = 0;
  let unbound = 0;
  for (const line of lines) {
    if (line.type !== "f64") continue;
    const name = loaded.functionNames[line.fn] ?? "?";
    const run = bound[name];
    if (run === undefined) {
      unbound += 1;
      continue;
    }
    seen.add(name);
    const where = `${name} ${line.label}`;
    let text = "none";
    let message = "no error";
    try {
      text = [run(line.args)].flat(2).map(toBits).join(",");
    } catch (e: unknown) {
      message = e instanceof Error ? e.message : "no error";
    }
    replayed += 1;
    if (line.status === 0) {
      assert.equal(text, line.want.map(toBits).join(","), where);
    } else {
      const code = [1, 2].includes(line.status & 255) ? "#NUM!" : "#VALUE!";
      assert.ok(message.startsWith(code), `${where}: ${message}, want ${code}`);
      if (line.field !== undefined) assert.ok(message.includes(line.field), where);
    }
  }
  console.log(`replayed ${String(replayed)} f64 lines; ${String(unbound)} not bound yet`);
  assert.equal(unbound, 0);
  assert.equal(replayed, lines.filter((line) => line.type === "f64").length);
  for (const name of Object.keys(bound)) assert.ok(seen.has(name), `no R line for ${name}`);
});

await test("the ten boundary-layer functions each replay oracle rows against the Rust results", async (): Promise<void> => {
  const ten =
    `thwaites_theta thwaites_lambda thwaites_l_cb thwaites_h_cb kp_delta_star_ratio kp_theta_ratio kp_wall_shear_parameter head_h1_cb head_entrainment_f_cb ludwieg_tillmann_cf`.split(
      " ",
    );
  // Oracle rows (mpmath, 50 digits) that the Rust tests compare with at relative 1e-12.
  const rows: [string, number[], number, number][] = (
    await readFixtureRows("tests/fixtures/x38_boundary_layer.tsv")
  ).map((f) => [f[0] ?? "", (f[2] ?? "").split(",").map(Number), Number(f[3]), 1e-12]);
  // Closed forms of tests/thwaites_kph.rs and the documented points of src/thwaites.rs.
  rows.push(
    ["kp_delta_star_ratio", [0], 3 / 10, 1e-12],
    ["kp_theta_ratio", [0], 37 / 315, 1e-12],
    ["kp_wall_shear_parameter", [0], 2, 1e-12],
    ["kp_wall_shear_parameter", [-12], 0, 1e-12],
    ["thwaites_lambda", [Math.sqrt((0.075 * 1e-5) / 2), 1e-5, 2], 0.075, 1e-12],
    ["thwaites_h_cb", [0], 2.59, 0.02],
  );
  const seen = new Set<string>();
  for (const [name, a, want, tol] of rows) {
    const got = bound[name]?.(a);
    assert.equal(typeof got, "number", `${name} gives no scalar`);
    const bound1 = tol === 0.02 ? tol : tol * Math.abs(want) + 1e-12;
    assert.ok(Math.abs(Number(got) - want) <= bound1, `${name} ${a.join(",")}`);
    seen.add(name);
  }
  // Flat plate: Blasius theta = 0.664 sqrt(nu x / U) within 2 percent, as the Rust doc test.
  const th = fns.thwaites_theta([[0, 0.5, 1]], [[10, 10, 10]], 1.5e-5);
  assert.ok(Math.abs(th / (0.664 * Math.sqrt(1.5e-5 / 10)) - 1) < 0.02);
  seen.add("thwaites_theta");
  for (const name of ten) assert.ok(seen.has(name), `no replay row for ${name}`);
});

await test("new custom functions reject invalid integer counts and enums", (): void => {
  for (const n of [-1, 0.5, NaN, Infinity, 2 ** 32, 2 ** 53]) {
    for (const run of [
      (): unknown => fns.lifting_line(8, 0.5, 0.1, 0, 6, n),
      (): unknown => fns.naca4_nodes(0, 0, 0.12, 0, n),
      (): unknown => fns.thin_naca4_fourier(0, 0, n),
      (): unknown => fns.vlm(8, 0.5, 0, 0.1, n),
    ])
      assert.throws(run, /#NUM!.*n/);
  }
  for (const te of [-1, 0.5, NaN, Infinity, 2]) {
    for (const run of [
      (): unknown => fns.naca4_thickness_max(0.12, te),
      (): unknown => fns.naca5_surface(0.3, 0.15, 0.12, 0.5, te),
      (): unknown => fns.naca4_nodes(0, 0, 0.12, te, 4),
    ])
      assert.throws(run, /#NUM!.*te/);
  }
  assert.throws((): unknown => fns.hess_smith([[0, 1, 2]], 0), /#NUM!.*nodes/);
});

await test("each bound function has exactly one matching custom function id", async (): Promise<void> => {
  const source =
    (await readFile(new URL("../src/functions.ts", import.meta.url), "utf8")) +
    (await readFile(new URL("../src/functions_air.ts", import.meta.url), "utf8"));
  const ids = [...source.matchAll(/@customfunction ([A-Z0-9_]+)/g)].map((match) => match[1]);
  assert.deepEqual(
    ids.sort(),
    Object.keys(bound)
      .map((name) => name.toUpperCase())
      .sort(),
  );
});

await test("bit conversion preserves zero sign and fixture argument bits", (): void => {
  for (const value of [0, -0, Infinity, -Infinity, NaN]) {
    assert.equal(toBits(fromBits(toBits(value))), toBits(value));
  }
  assert.ok(results.lines.some((line) => line.field === undefined));
  assert.ok(results.lines.some((line) => line.status !== 0 && line.want.length === 0));
});

await test("station vector lengths are checked before the wasm call", (): void => {
  const calls: [number, number[], number[]][] = [];
  setEngine({
    ...loaded,
    f64: {
      ...loaded.f64,
      thwaitesTheta: (nu, x, u): number => {
        calls.push([nu, Array.from(x), Array.from(u)]);
        return 0;
      },
    },
  });
  try {
    for (const [x, u] of [
      [[[0, 1]], [[1]]],
      [[[]], [[]]],
      [[[0]], [[1]]],
    ]) {
      assert.ok(x && u);
      assert.throws(() => fns.thwaites_theta(x, u, 1e-5), /#NUM!.*x/);
    }
    assert.equal(calls.length, 0, "invalid ranges must not reach the engine");
    assert.equal(fns.thwaites_theta([[0], [1]], [[1, 2]], 1e-5), 0);
    assert.deepEqual(calls, [[1e-5, [0, 1], [1, 2]]]);
  } finally {
    setEngine(loaded);
  }
});

await test("the seven airspeed functions at a standard altitude give the Excel error for an invalid input", (): void => {
  for (const [name, args] of [
    ["cas_from_mach_at_altitude", [0.8, 90000]],
    ["mach_from_cas_at_altitude", [-1, 0]],
    ["tas_from_mach_at_altitude", [-1, 0]],
    ["tas_from_cas_at_altitude", [200, 90000]],
    ["cas_from_tas_at_altitude", [Number.NaN, 0]],
    ["eas_from_cas_at_altitude", [-1, 0]],
    ["dynamic_pressure_at_altitude", [0.8, -6000]],
  ] as const) {
    const run = bound[name];
    assert.ok(run, name);
    assert.throws(() => run([...args]), /^.*#NUM!/, name);
  }
});
