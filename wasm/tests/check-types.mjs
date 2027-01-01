// Checks that wasm/js/aero-basic.d.ts declares exactly the exports of wasm/js/aero-basic.js and
// the members of `load(...).f64`, and that wasm/js/package.json is public with no dependencies.
// Node standard library only. Usage: node wasm/tests/check-types.mjs <module.wasm>
import { readFile } from 'node:fs/promises';

const dir = new URL('../js/', import.meta.url);
const [wasmPath] = process.argv.slice(2);
const problems = [];
/** @param {string} text */
const problem = (text) => { problems.push(text); };
/** @param {Iterable<string>} a @param {Iterable<string>} b */
const same = (a, b) => JSON.stringify([...a].sort()) === JSON.stringify([...b].sort());

const js = await readFile(new URL('aero-basic.js', dir), 'utf8');
const dts = await readFile(new URL('aero-basic.d.ts', dir), 'utf8');
if (/^\s*export\s*(\{|default\b)/m.test(js)) problem('aero-basic.js uses `export {` or `export default`');
const written = [...js.matchAll(/^export\s+(?:async\s+)?(?:const|let|class|function\*?)\s+([A-Za-z_$][\w$]*)/gm)].map((x) => x[1]);
const mod = await import(new URL('aero-basic.js', dir).href);
const runtime = Object.keys(mod);
if (!same(written, runtime)) problem(`exports of aero-basic.js ${written} differ from the module keys ${runtime}`);
const declared = [...dts.matchAll(/^export\s+declare\s+(?:const|let|class|function)\s+([A-Za-z_$][\w$]*)/gm)].map((x) => x[1]);
for (const name of runtime) if (!declared.includes(name)) problem(`export ${name} has no declaration in aero-basic.d.ts`);
for (const name of declared) if (!runtime.includes(name)) problem(`declaration ${name} has no export in aero-basic.js`);

const body = /^export\s+interface\s+Functions\s*\{([^}]*)\}/m.exec(dts);
const forms = /^export\s+interface\s+NumberForms\s*\{([\s\S]*?)\n\}/m.exec(await readFile(new URL('number-forms.d.ts', dir), 'utf8'));
if (!forms) problem('number-forms.d.ts has no interface NumberForms');
const members = body ? [...new Set([...(body[1] + (forms?.[1] ?? '')).matchAll(/^\s*([A-Za-z_$][\w$]*)\s*\(/gm)].map((x) => x[1]))] : [];
if (!body) problem('aero-basic.d.ts has no interface Functions');
const m = await mod.load(await readFile(wasmPath));
const keys = Object.keys(m.f64);
if (!same(members, keys)) problem(`Functions [${members}] differs from Object.keys(m.f64) [${keys}]`);

const pkg = JSON.parse(await readFile(new URL('package.json', dir), 'utf8'));
if ('private' in pkg) problem('package.json has "private"');
if (pkg.publishConfig?.access !== 'public') problem('package.json has no publishConfig.access public');
for (const key of ['dependencies', 'devDependencies', 'peerDependencies', 'optionalDependencies', 'bundledDependencies']) {
  if (key in pkg) problem(`package.json has ${key}`);
}

if (problems.length > 0) {
  for (const p of problems) console.error(`types check: ${p}`);
  process.exit(1);
}
console.log(`types check: ${runtime.length} exports and ${members.length} Functions members declared, package public`);
