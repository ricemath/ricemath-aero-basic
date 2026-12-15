import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { test } from "node:test";
import { load } from "../../wasm/js/aero-basic.js";
import { setEngine } from "../src/engine.ts";
import * as fns from "../src/functions.ts";
import { readFixtureRows, readResults, toBits } from "./lib/fixtures.ts";

type Bound = (a: number[]) => number[][] | number;
const at = (a: number[], i: number): number => a[i] ?? NaN;
const pairs = (flat: number[]): number[][] => {
  const rows: number[][] = [];
  for (let i = 0; i < flat.length; i += 2) rows.push(flat.slice(i, i + 2));
  return rows;
};

// Row arguments are in the module order; each entry maps them to one custom function.
const bound: Record<string, Bound> = {
  solve_dense: (a) => fns.solve_dense(rowsOf(a), rowsOf(a).length),
  naca4_thickness: (a) => fns.naca4_thickness(at(a, 0), at(a, 1), at(a, 2)),
  naca4_camber: (a) => fns.naca4_camber(at(a, 0), at(a, 1), at(a, 2)),
  naca4_surface: (a) => fns.naca4_surface(at(a, 0), at(a, 1), at(a, 2), at(a, 3), at(a, 4)),
  naca4_thickness_max: (a) => fns.naca4_thickness_max(at(a, 0), at(a, 1)),
  joukowski_point: (a) => fns.joukowski_point(at(a, 0), at(a, 1), at(a, 2)),
  joukowski_lift: (a) => fns.joukowski_lift(at(a, 0), at(a, 1), at(a, 2)),
  joukowski_cp: (a) => fns.joukowski_cp(at(a, 0), at(a, 1), at(a, 2), at(a, 3)),
  lifting_line: (a) => fns.lifting_line(at(a, 0), at(a, 1), at(a, 2), at(a, 3), at(a, 4), at(a, 5)),
  elliptic_wing: (a) => fns.elliptic_wing(at(a, 0), at(a, 1), at(a, 2)),
  naca5_constants: (a) => fns.naca5_constants(at(a, 0), at(a, 1)),
  naca5_camber: (a) => fns.naca5_camber(at(a, 0), at(a, 1), at(a, 2)),
  naca5_surface: (a) => fns.naca5_surface(at(a, 0), at(a, 1), at(a, 2), at(a, 3), at(a, 4)),
  naca4_nodes: (a) => fns.naca4_nodes(at(a, 0), at(a, 1), at(a, 2), at(a, 3), at(a, 4)),
  hess_smith: (a) => fns.hess_smith(pairs(a.slice(1)), at(a, 0)),
  thin_naca4: (a) => fns.thin_naca4(at(a, 0), at(a, 1), at(a, 2)),
  thin_naca4_fourier: (a) => fns.thin_naca4_fourier(at(a, 0), at(a, 1), at(a, 2)),
  vlm: (a) => fns.vlm(at(a, 0), at(a, 1), at(a, 2), at(a, 3), at(a, 4)),
};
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
