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
const notInWasm = [
  "cas_from_mach",
  "cas_from_tas",
  "compressibility_ratio",
  "dynamic_pressure",
  "dynamic_pressure_from_tas",
  "dynamic_pressure_gamma",
  "eas_from_cas",
  "eas_from_mach",
  "eas_from_tas",
  "feet_to_m",
  "impact_pressure",
  "impact_pressure_at_altitude",
  "impact_pressure_gamma",
  "kinematic_viscosity",
  "knots_to_ms",
  "mach_from_cas",
  "mach_from_impact_pressure",
  "mach_from_impact_pressure_gamma",
  "mach_from_tas",
  "reynolds_number",
  "reynolds_per_length",
  "static_temperature",
  "sutherland_viscosity",
  "tas_from_cas",
  "tas_from_eas",
  "tas_from_mach",
  "total_temperature",
];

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
