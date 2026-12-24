// One-off helper: prints the measured overload lines for wasm/js/aero-basic.d.ts from its plain lines.
import { readFileSync } from 'node:fs';

const src = readFileSync(new URL('../js/aero-basic.d.ts', import.meta.url), 'utf8').split('\n');
const fields = {
  Camber: ['yc', 'slope'], Surface: ['xu', 'yu', 'xl', 'yl'], ThicknessMax: ['x', 'value'], Point: ['x', 'y'],
  JoukowskiLift: ['cl', 'chord', 'gamma'], WingLift: ['CL', 'CDi'], Naca5Constants: ['m', 'k1'],
  ThinAirfoil: ['alpha_l0', 'cl', 'cm_le', 'cm_c4'], MeanLineGH: ['g', 'h'],
};
const exact = new Set(['te', 'n', 'designation']);
const skip = new Set(['solveDense', 'liftingLine', 'naca4Nodes', 'hessSmith', 'vlm', 'thwaitesTheta', 'liftingLineGeneral', 'vlmGeneral', 'naca5ReflexConstants', 'call']);
const out = [];
for (const line of src) {
  const m = /^ {2}(\w+)\((.*)\): (\w+);$/u.exec(line);
  if (m === null || skip.has(m[1])) continue;
  const [, name, params, ret] = m;
  const measured = params.split(', ').map((p) => {
    const [pn, pt] = p.split(': ');
    return exact.has(pn) ? p : `${pn}: ${pt === 'number' ? 'Measurable' : pt}`;
  });
  const result = ret === 'number' ? 'MeasuredValue' : `MeasuredFields<${fields[ret].map((f) => `'${f}'`).join(' | ')}>`;
  out.push(`${name}|  ${name}(${measured.join(', ')}): ${result};`);
}
console.log(out.join('\n'));
