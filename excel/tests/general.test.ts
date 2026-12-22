import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { test } from "node:test";
import { load } from "../../wasm/js/aero-basic.js";
import { setEngine } from "../src/engine.ts";
import { lifting_line_general, vlm_general } from "../src/functions.ts";
const path = process.env.RICEMATH_AERO_BASIC_WASM;
assert.ok(path);
setEngine(await load(await readFile(path)));
await test("expanded wing references at Rust tolerances", async (): Promise<void> => {
  for (const name of ["lifting_line_general", "vlm_general"]) {
    const text = await readFile(`tests/data/${name}.tsv`, "utf8");
    for (const line of text.trim().split("\n")) {
      if (line.startsWith("#") || line.startsWith("function")) continue;
      const f = line.split("\t");
      if (name === "lifting_line_general" && f[0] !== name) continue;
      let got: number;
      let want: number;
      let bound: number;
      if (name === "lifting_line_general") {
        const a = (f[3] ?? "").split(",").map(Number);
        got =
          lifting_line_general(Number(a[0]), Number(a[1]), Number(a[2]), [a.slice(4)])[0]?.[
            Number(f[4])
          ] ?? NaN;
        want = Number(f[5]);
        bound = Number(f[7]) * Number.EPSILON * Math.max(0.01, Math.abs(want));
      } else {
        const a = (f[2] ?? "").split(",");
        got =
          vlm_general(
            Number(a[0]),
            Number(a[1]),
            Number(a[2]),
            Number(a[3]),
            Number(a[5]),
            Number(a[6]),
            a[7] === "cosine" ? 1 : 0,
            Number(a[4]),
            Number(a[8]),
            Number(a[9]),
            [a[10] === "-" ? [] : (a[10] ?? "").split(";").map(Number)],
          )[0]?.[Number(f[3])] ?? NaN;
        want = Number(f[4]);
        bound = 1e-10 * Math.max(1e-3, Math.abs(want));
      }
      assert.ok(Math.abs(got - want) <= bound, line);
    }
  }
});
await test("expanded wing invalid inputs", (): void => {
  assert.throws((): unknown => lifting_line_general(0, 1, 6, [[0.1]]), /aspect_ratio/);
  assert.throws((): unknown => vlm_general(8, 1, 0, 0.1, 3, 1), /strips/);
});
await test("documented expanded wing outputs", (): void => {
  const show = (v: number[][]): string =>
    (v[0] ?? []).map((x: number): string => x.toFixed(6)).join(" ");
  assert.equal(
    show(lifting_line_general(8, 0.4, 6, [[0.06, 0.1, 0.12]])),
    "0.466521 0.009426 0.020240",
  );
  assert.equal(show(vlm_general(6, 1, 0, 0.1, 10, 1)), "0.443139 0.009611 -0.110231");
});
