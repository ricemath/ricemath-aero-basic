import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { test } from "node:test";
import { load } from "../../wasm/js/aero-basic.js";
import { setEngine } from "../src/engine.ts";
import * as fns from "../src/functions.ts";
import { fromBits, readFixtureRows, readResults, toBits } from "./lib/fixtures.ts";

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
  const seen = new Set<string>();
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
      if (text !== line.want.map(toBits).join(",")) differences.push(`${where}: bits ${text}`);
    } else {
      const code = [1, 2].includes(line.status & 255) ? "#NUM!" : "#VALUE!";
      const named = line.field === undefined || message.includes(line.field);
      if (!message.startsWith(code) || !named)
        differences.push(`${where}: ${message}, want ${code}`);
    }
  }
  console.log(`replayed ${String(replayed)} f64 lines; ${String(unbound)} not bound yet`);
  assert.deepEqual(differences.slice(0, 20), []);
  assert.equal(unbound, 0);
  assert.equal(replayed, 1448);
  for (const name of Object.keys(bound)) assert.ok(seen.has(name), `no R line for ${name}`);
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
  const source = await readFile(new URL("../src/functions.ts", import.meta.url), "utf8");
  const ids = [...source.matchAll(/@customfunction ([A-Z0-9_]+)/g)].map((match) => match[1]);
  assert.deepEqual(
    ids.toSorted(),
    Object.keys(bound)
      .map((name) => name.toUpperCase())
      .toSorted(),
  );
});

await test("bit conversion preserves zero sign and fixture argument bits", async (): Promise<void> => {
  for (const value of [0, -0, Infinity, -Infinity, NaN]) {
    assert.equal(toBits(fromBits(toBits(value))), toBits(value));
  }
  const { lines } = await readResults(resultsPath);
  assert.ok(lines.some((line) => line.field === undefined));
  assert.ok(lines.some((line) => line.status !== 0 && line.want.length === 0));
});
