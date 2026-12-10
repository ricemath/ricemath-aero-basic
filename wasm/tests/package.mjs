// Tests the npm package @ricemath/aero-basic as a user gets it: runs wasm/build-npm.sh, packs
// wasm/js/ with `npm pack`, installs the tarball offline into a temporary folder, imports the
// package from there and checks `load()` (no argument) and `load(bytes)` against the recorded
// native results of wasm/examples/fixture_results.rs. Node standard library only.
// Usage: node --test wasm/tests/package.mjs
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { mkdtemp, readFile, rm, writeFile, access } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const root = fileURLToPath(new URL('../../', import.meta.url));
const pkgDir = join(root, 'wasm', 'js');

/** @param {string} cmd @param {string[]} args @param {string} cwd */
const run = (cmd, args, cwd) => {
  const r = spawnSync(cmd, args, { cwd, encoding: 'utf8', maxBuffer: 64 << 20 });
  assert.equal(r.status, 0, `${cmd} ${args.join(' ')} failed:\n${r.stdout}\n${r.stderr}`);
  return r.stdout;
};

const view = new DataView(new ArrayBuffer(8));
/** @param {string} h 16 hex digits of the bits */
const fromHex = (h) => { view.setBigUint64(0, BigInt(`0x${h}`)); return view.getFloat64(0); };
/** @param {number} v */
const toHex = (v) => { view.setFloat64(0, v); return view.getBigUint64(0).toString(16).padStart(16, '0'); };

test('npm pack tarball installs, load() and load(bytes) give the recorded results', { timeout: 60_000 }, async () => {
  const tmp = await mkdtemp(join(tmpdir(), 'aero-basic-npm-'));
  try {
    // wasm/build-npm.sh output: the module and the copied files are in wasm/js/.
    run('bash', [join(root, 'wasm', 'build-npm.sh')], root);
    for (const f of ['aero-basic.wasm', 'LICENSE-MIT', 'LICENSE-APACHE', 'NOTICE']) await access(join(pkgDir, f));

    const pkg = JSON.parse(await readFile(join(pkgDir, 'package.json'), 'utf8'));
    assert.equal('private' in pkg, false, 'package.json has "private"');
    const cargo = await readFile(join(root, 'Cargo.toml'), 'utf8');
    assert.equal(pkg.version, /^version\s*=\s*"([^"]+)"/m.exec(cargo)?.[1], 'version differs from Cargo.toml');

    // Repository fields: they must name the repository of the root Cargo.toml (npm checks it for provenance).
    const repo = /^repository\s*=\s*"([^"]+)"/m.exec(cargo)?.[1];
    assert.ok(repo, 'Cargo.toml has no "repository" field');
    assert.equal(pkg.repository?.url, `git+${repo}.git`, 'package.json field "repository.url" differs from Cargo.toml "repository" + ".git"');
    assert.ok(typeof pkg.homepage === 'string' && pkg.homepage.startsWith(repo), 'package.json field "homepage" does not start with the Cargo.toml "repository"');
    assert.ok(typeof pkg.bugs?.url === 'string' && pkg.bugs.url.startsWith(repo), 'package.json field "bugs.url" does not start with the Cargo.toml "repository"');
    assert.ok(Array.isArray(pkg.keywords) && pkg.keywords.length > 0, 'package.json field "keywords" is missing or empty');

    // The tarball lists the .wasm file and no file outside the "files" list (package.json is always packed).
    const packed = JSON.parse(run('npm', ['pack', '--json', '--pack-destination', tmp], pkgDir));
    const listed = packed[0].files.map((/** @type {{ path: string }} */ f) => f.path).sort();
    assert.ok(listed.includes('aero-basic.wasm'), `tarball has no aero-basic.wasm: ${listed}`);
    const allowed = new Set([...pkg.files, 'package.json']);
    assert.deepEqual(listed.filter((/** @type {string} */ p) => !allowed.has(p)), [], 'tarball has a file outside "files"');
    assert.deepEqual(listed, [...allowed].sort(), 'tarball misses a file of "files"');
    console.log(`npm pack files: ${listed.join(' ')}`);

    // Install the tarball into a temporary project, offline.
    const app = join(tmp, 'app');
    run('mkdir', ['-p', app], tmp);
    await writeFile(join(app, 'package.json'), '{"name":"app","private":true,"type":"module"}\n');
    run('npm', ['install', '--offline', '--no-audit', '--no-fund', '--no-package-lock', '--cache', join(tmp, 'cache'),
      join(tmp, packed[0].filename)], app);
    const entry = join(app, 'node_modules', '@ricemath', 'aero-basic', 'aero-basic.js');
    const mod = await import(pathToFileURL(entry).href);

    // No file of the packed tarball may name the old repository.
    const installedDir = join(app, 'node_modules', '@ricemath', 'aero-basic');
    for (const p of listed) {
      const bytes = await readFile(join(installedDir, p));
      assert.equal(bytes.includes('ricemath-aero-basic-rust'), false, `tarball file "${p}" contains the text "ricemath-aero-basic-rust"`);
    }

    // One recorded value: the first ok f64 naca4_thickness row of the native results.
    const tsv = run('cargo', ['run', '--locked', '--release', '--quiet', '-p', 'ricemath-aero-basic-wasm',
      '--example', 'fixture_results'], root);
    const m = await mod.load();
    const fn = m.functionNames.indexOf('naca4_thickness');
    assert.ok(fn >= 0, 'module has no naca4_thickness');
    const row = tsv.split('\n').map((l) => l.split('\t'))
      .find((f) => f[0] === 'R' && f[1] === 'f64' && Number(f[2]) === fn && f[6] === '0');
    assert.ok(row, 'no recorded f64 naca4_thickness row with status 0');
    const args = row[4] === '-' ? [] : row[4].split(',').map(fromHex);
    const want = row[5].split(',');
    assert.deepEqual(m.f64.call('naca4_thickness', args).map(toHex), want, `load(): row ${row[3]}`);

    // load(bytes) still works and gives the same bits.
    const bytes = await readFile(join(app, 'node_modules', '@ricemath', 'aero-basic', 'aero-basic.wasm'));
    const mb = await mod.load(bytes);
    assert.equal(mb.version, m.version);
    assert.deepEqual(mb.f64.call('naca4_thickness', args).map(toHex), want, `load(bytes): row ${row[3]}`);
  } finally {
    await rm(tmp, { recursive: true, force: true });
  }
});
