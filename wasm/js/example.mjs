// Example of docs/wasm.md: typical calls of different modules and one failed call.
// Usage: node wasm/js/example.mjs <path of ricemath_aero_basic_wasm.wasm>
// Every number comes from the module; the gate compares the output with docs/wasm.md.
import { readFile } from 'node:fs/promises';
import { load, AeroBasicError } from './aero-basic.js';

const path = process.argv[2];
if (path === undefined) throw new Error('usage: node wasm/js/example.mjs <module.wasm>');
const m = await load(await readFile(path));
const list = (/** @type {Record<string, number>} */ r) => Object.values(r).join(' ');

console.log(`version ${m.version}`);
console.log(`naca4Thickness t=0.12 x=0.3: ${m.f64.naca4Thickness(0.12, 0.3, 0)}`);
console.log(`naca5Camber cl=0.3 p=0.15 x=0.25: ${list(m.f64.naca5Camber(0.3, 0.15, 0.25))}`);
console.log(`joukowskiLift mu=(0.1,0.1) alpha=0.05: ${list(m.f64.joukowskiLift(0.1, 0.1, 0.05))}`);
console.log(`liftingLine AR=8 taper=0.5 n=4: ${list(m.f64.liftingLine(8, 0.5, 0.05, 0, 6.283185307179586, 4))}`);
console.log(`thinNaca4 f32 m=0.02 p=0.4 alpha=0.05: ${list(m.f32.thinNaca4(0.02, 0.4, 0.05))}`);
try {
  m.f64.naca4Thickness(0, 0.3, 0);
  console.log('failed call naca4Thickness t=0: no error');
} catch (e) {
  if (!(e instanceof AeroBasicError)) throw e;
  console.log(`failed call naca4Thickness t=0: status ${e.status} code ${e.code} input "${e.input}" reason "${e.reason}"`);
}
