// Example of docs/excel.md: formulas of different modules as an Excel user sees them.
// Usage: node --experimental-strip-types excel/examples/example.ts <module.wasm>
// Every number comes from the module; excel/tests/docs.test.ts compares the output with the document.
import { readFile } from "node:fs/promises";
import { load } from "../../wasm/js/aero-basic.js";
import { setEngine } from "../src/engine.ts";
import {
  joukowski_lift,
  lifting_line,
  naca4_thickness,
  naca5_camber,
  solve_dense,
  thin_naca4,
} from "../src/functions.ts";

const path = process.argv[2];
if (path === undefined) throw new Error("usage: example.ts <module.wasm>");
setEngine(await load(await readFile(path)));

/** Shows a number with 12 significant digits, as a cell does. */
function cell(value: number): string {
  return String(Number(value.toPrecision(12)));
}
/** Shows a one-row result as spilled cells. */
function spill(rows: number[][]): string {
  return (rows[0] ?? []).map(cell).join(" ");
}
/** Shows the error cell of a failed formula: the code and the hover message. */
function failure(formula: string, run: () => unknown): string {
  try {
    run();
    return `${formula} -> no error`;
  } catch (error: unknown) {
    if (!(error instanceof Error)) throw error;
    const [code = "", ...message] = error.message.split(": ");
    return `${formula} -> ${code} (${message.join(": ")})`;
  }
}

console.log(`=AEROBASIC.NACA4_THICKNESS(0.12, 0.3, 0) -> ${cell(naca4_thickness(0.12, 0.3, 0))}`);
console.log(`=AEROBASIC.NACA5_CAMBER(0.3, 0.15, 0.25) -> ${spill(naca5_camber(0.3, 0.15, 0.25))}`);
console.log(
  `=AEROBASIC.JOUKOWSKI_LIFT(0.1, 0.1, 0.05) -> ${spill(joukowski_lift(0.1, 0.1, 0.05))}`,
);
console.log(
  `=AEROBASIC.LIFTING_LINE(8, 0.5, 0.05, 0, 6.283185307179586, 4) -> ${spill(lifting_line(8, 0.5, 0.05, 0, 6.283185307179586, 4))}`,
);
console.log(`=AEROBASIC.THIN_NACA4(0.02, 0.4, 0.05) -> ${spill(thin_naca4(0.02, 0.4, 0.05))}`);
console.log(failure("=AEROBASIC.NACA4_THICKNESS(0, 0.3, 0)", () => naca4_thickness(0, 0.3, 0)));
const singular = [
  [1, 2, 3],
  [2, 4, 6],
];
console.log(failure("=AEROBASIC.SOLVE_DENSE(A1:C2, 2)", () => solve_dense(singular, 2)));
