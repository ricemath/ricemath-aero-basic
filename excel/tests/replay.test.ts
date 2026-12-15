import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { test } from "node:test";
import { load } from "../../wasm/js/aero-basic.js";
import { setEngine } from "../src/engine.ts";
import * as fns from "../src/functions.ts";
import { readFixtureRows, readResults, toBits } from "./lib/fixtures.ts";

type Bound = (a: number[]) => number[][] | number;
const spread =
  (fn: unknown): Bound =>
  (a) =>
    (fn as (...x: number[]) => number[][] | number)(...a);
const pairs = (flat: number[]): number[][] =>
  Array.from({ length: flat.length >> 1 }, (_, i) => flat.slice(2 * i, 2 * i + 2));

// Row arguments are in the module order; each entry maps them to one custom function.
const bound: Record<string, Bound> = {
  solve_dense: (a) => fns.solve_dense(rowsOf(a), rowsOf(a).length),
  hess_smith: (a) => fns.hess_smith(pairs(a.slice(1)), a[0] ?? NaN),
};
for (const name of `naca4_thickness naca4_camber naca4_surface naca4_thickness_max joukowski_point
  joukowski_lift joukowski_cp lifting_line elliptic_wing naca5_constants naca5_camber naca5_surface
  naca4_nodes thin_naca4 thin_naca4_fourier vlm`.split(/\s+/)) {
  bound[name] = spread((fns as Record<string, unknown>)[name]);
}
function rowsOf(flat: number[]): number[][] {
  const n = Math.round((Math.sqrt(4 * flat.length + 1) - 1) / 2);
  return Array.from({ length: n }, (_, i) => flat.slice(i * (n + 1), (i + 1) * (n + 1)));
}

const wasmPath = process.env.RICEMATH_AERO_BASIC_WASM;
const resultsPath = process.env.RICEMATH_AERO_BASIC_RESULTS;
await test("the results file is named", (): void => {
  assert.ok(resultsPath, "RICEMATH_AERO_BASIC_RESULTS must name the fixture results file");
  assert.ok(wasmPath, "RICEMATH_AERO_BASIC_WASM must name the wasm module");
});
assert.ok(resultsPath && wasmPath);
const loaded = await load(await readFile(wasmPath));
setEngine(loaded);

await test("every f64 member of the wrapper has one custom function", (): void => {
  const members = Object.keys(loaded.f64).filter((name) => name !== "call");
  assert.ok(members.length >= 18, "the wrapper lists its f64 members");
  for (const member of members) {
    const name = member.replace(/[A-Z]/g, (c) => `_${c.toLowerCase()}`);
    assert.equal(
      typeof (fns as Record<string, unknown>)[name],
      "function",
      `no custom function for member ${member}`,
    );
    assert.ok(bound[name], `replay does not bind member ${member}`);
  }
});

await test("the fixture files have 1448 rows each", async (): Promise<void> => {
  for (const file of ["cases.tsv", "cases_f32.tsv"]) {
    assert.equal((await readFixtureRows(`tests/fixtures/${file}`)).length, 1448, file);
  }
});

await test("every f64 R line gives the same bits or the mapped Excel error", async (): Promise<void> => {
  const { lines, end } = await readResults(resultsPath);
  assert.equal(end, lines.length, "END count");
  let replayed = 0;
  let unbound = 0;
  const differences: string[] = [];
  for (const line of lines) {
    if (line.type !== "f64") continue;
    const name = loaded.functionNames[line.fn] ?? "?";
    const run = bound[name];
    if (run === undefined) {
      unbound += 1;
      continue;
    }
    const where = `${name} ${line.label}`;
    let got: number[] | undefined;
    let failure: unknown;
    try {
      const value = run(line.args);
      got = typeof value === "number" ? [value] : value.flat();
    } catch (e: unknown) {
      failure = e;
    }
    replayed += 1;
    if (line.status === 0) {
      const text = got?.map(toBits).join(",") ?? "none";
      if (text !== line.want.map(toBits).join(",")) differences.push(`${where}: bits ${text}`);
    } else {
      const code = [1, 2].includes(line.status & 255) ? "#NUM!" : "#VALUE!";
      const message = failure instanceof Error ? failure.message : "no error";
      const named = line.field === undefined || message.includes(line.field);
      if (!message.startsWith(code) || !named)
        differences.push(`${where}: ${message}, want ${code}`);
    }
  }
  console.log(`replayed ${String(replayed)} f64 lines; ${String(unbound)} not bound yet`);
  assert.deepEqual(differences.slice(0, 20), []);
  assert.equal(unbound, 0);
  assert.ok(replayed > 0);
});
