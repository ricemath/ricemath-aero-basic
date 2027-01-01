import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { test } from "node:test";

const root = join(import.meta.dirname, "../..");

/** C functions that have no custom function, with the reason for each. */
const callbackOrCOnly: Record<string, string> = {
  lifting_line_nonlinear:
    "it takes a section callback, and a worksheet function has no callback channel",
  error_kind: "it reads a C error code; the add-in turns each error into an Excel error",
  error_kind_name: "it reads a C error code; the add-in turns each error into an Excel error",
  version: "it gives the version of the C library, which is not a worksheet quantity",
};

/** C functions that the WebAssembly package in wasm/ does not have; the add-in goes over that package. */
const notInWasm: string[] = [];

await test("every function of the C header is a custom function, or has a reason", (): void => {
  const header = readFileSync(join(root, "capi/include/ricemath_aerobasic.h"), "utf8");
  const source =
    readFileSync(join(root, "excel/src/functions.ts"), "utf8") +
    readFileSync(join(root, "excel/src/functions_u.ts"), "utf8") +
    readFileSync(join(root, "excel/src/functions_air.ts"), "utf8");
  const names = new Set<string>();
  for (const m of header.matchAll(/rm_aerobasic_([a-z0-9_]+)\(/g)) {
    const name = m[1] ?? "";
    if (!name.endsWith("_f32")) names.add(name);
  }
  assert.ok(names.size > 70, `only ${String(names.size)} functions in the header`);
  const missing: string[] = [];
  for (const name of names) {
    if (name in callbackOrCOnly || notInWasm.includes(name)) continue;
    if (!source.includes(`export function ${name}(`)) missing.push(name);
  }
  assert.deepEqual(missing, [], `excel/src has no custom function for: ${missing.join(" ")}`);
  for (const name of notInWasm) assert.ok(names.has(name), `${name} is not in the header`);
});

await test("Given worksheet callbacks are unavailable, when coverage is checked, then nonlinear lifting line has its technical reason and no gap", (): void => {
  const coverage = readFileSync(join(root, "docs/language-coverage.md"), "utf8");
  const reason = callbackOrCOnly.lifting_line_nonlinear;
  assert.ok(reason);
  assert.ok(coverage.includes(`| excel | lifting_line_nonlinear | ${reason} |`));
  const gaps = readFileSync(join(root, "tools/language_gaps/excel.txt"), "utf8");
  assert.ok(!gaps.split("\n").includes("lifting_line_nonlinear"));
});
