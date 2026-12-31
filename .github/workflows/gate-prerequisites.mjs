// Prerequisite block of tools/gate.sh: a missing tool or Rust target fails before cargo.
// Run: node --test .github/workflows/gate-prerequisites.mjs
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { mkdtempSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import test from 'node:test';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '../..');
const gate = join(root, 'tools', 'gate.sh');

const TOOLS = [
  'bash', 'sh', 'awk', 'basename', 'cat', 'cp', 'cut', 'diff', 'dirname', 'env', 'find',
  'git', 'grep', 'chmod', 'sha256sum', 'ld', 'as', 'ar', 'head', 'ls', 'mkdir', 'mktemp', 'nm', 'pkg-config', 'readlink',
  'sed', 'sort', 'tail', 'tar', 'tee', 'touch', 'tr', 'uname',
  'c++', 'cargo', 'clang-tidy', 'cppcheck', 'dotnet', 'g++', 'gcc', 'gnatcheck',
  'gnatformat', 'gnatprove', 'gprbuild', 'gprls', 'javac', 'java', 'javadoc', 'jar',
  'node', 'ruff', 'rustc', 'rustup', 'tsc', 'python3', 'cc', 'qemu-aarch64',
  'aarch64-linux-gnu-gcc', 'pyright', 'maturin', 'perl', 'prove', 'make', 'R', 'Rscript',
  'eslint', 'prettier', 'octave', 'mkoctfile', 'x86_64-w64-mingw32-gcc', 'wine', 'go',
  'gofumpt', 'goimports', 'staticcheck', 'golangci-lint', 'podchecker', 'perlcritic',
  'perltidy', 'mh_style', 'mh_lint', 'mh_metric', 'fpm', 'gfortran', 'cobc', 'kotlinc',
  'php', 'swift', 'swiftc',
];
const TARGETS = [
  'thumbv7em-none-eabihf', 'aarch64-unknown-linux-gnu', 'wasm32-unknown-unknown',
  'x86_64-pc-windows-gnu',
];
const HASH = '0123456789abcdef0123456789abcdef01234567';

function writeStub(bin, name, body) {
  writeFileSync(join(bin, name), `#!/bin/sh\n${body}\n`, { mode: 0o755 });
}

function makeBin(base, opts) {
  const bin = join(base, 'bin');
  mkdirSync(bin);
  const listed = TARGETS.filter((target) => target !== opts.targetMissing);
  for (const tool of TOOLS) {
    if (tool === opts.without || opts.withoutMany?.includes(tool) || (tool === 'gnatcheck' && opts.ownGnatcheck)) continue;
    let body = 'exit 0';
    if (tool === 'cargo') {
      const fmtStatus = opts.missingComponent === 'fmt' ? 'exit 1' : 'exit 0';
      const clippyStatus = opts.missingComponent === 'clippy' ? 'exit 1' : 'exit 0';
      body = [
        `if [ "$1" = fmt ] && [ "$2" = --version ]; then ${fmtStatus}; fi`,
        `if [ "$1" = clippy ] && [ "$2" = --version ]; then ${clippyStatus}; fi`,
        'echo "unexpected cargo invocation"',
        'exit 73',
      ].join('\n');
    } else if (tool === 'rustup') {
      if (opts.rustupFails) body = 'exit 9';
      else if (listed.length === 0) body = 'exit 0';
      else body = `printf '%s\\n' ${listed.map((target) => `'${target}'`).join(' ')}`;
    }
    if (tool === 'python3') {
      body = 'case "$3" in maturin|build) exit 1 ;; esac\nexit 0';
      if (opts.moduleMissing?.startsWith('Python module ')) {
        body = `[ "$3" != '${opts.moduleMissing.slice(14)}' ]`;
      }
    }
    if (tool === 'perl' && opts.moduleMissing?.startsWith('Perl module ')) {
      body = `[ "$1" != '-M${opts.moduleMissing.slice(12)}' ]`;
    }
    if (tool === 'Rscript' && opts.moduleMissing?.startsWith('R package ')) {
      body = `[ "$3" != '${opts.moduleMissing.slice(10)}' ]`;
    }
    writeStub(bin, tool, body);
  }
  return bin;
}

function runGate(opts = {}) {
  const base = mkdtempSync(join(tmpdir(), 'gate-prereq-'));
  try {
    const bin = makeBin(base, opts);
    const home = join(base, 'home');
    mkdirSync(home);
    if (opts.ownGnatcheck) {
      const bin = join(home, '.local/opt/gnatcheck/gate-bin');
      mkdirSync(bin, { recursive: true });
      writeStub(bin, 'gnatcheck', 'exit 0');
    }
    for (const name of ['@types/node', 'typescript-eslint']) {
      if (opts.moduleMissing !== `Node package ${name}`) {
        mkdirSync(join(home, '.local/share/ricemath-js-tools/node_modules', name), { recursive: true });
      }
    }
    return spawnSync('/bin/bash', [gate], {
      cwd: root,
      env: { HOME: home, PATH: bin },
      encoding: 'utf8',
      timeout: 5000,
    });
  } finally {
    rmSync(base, { recursive: true, force: true });
  }
}

function expectFailure(opts, message) {
  const result = runGate(opts);
  const out = `${result.stdout ?? ''}${result.stderr ?? ''}`;
  assert.equal(result.status, 1, out);
  assert.ok(out.includes(message), out);
  assert.equal(out.includes('SKIPPED'), false, out);
  assert.equal(out.includes('GATE GREEN'), false, out);
  assert.equal(out.includes('unexpected cargo invocation'), false, out);
}

for (const tool of TOOLS) {
  test(`missing tool ${tool}`, () => {
    expectFailure({ without: tool }, `MISSING TOOL: ${tool}`);
  });
}

for (const target of TARGETS) {
  test(`missing Rust target ${target}`, () => {
    expectFailure(
      { targetMissing: target },
      `MISSING TOOL: Rust target ${target}`,
    );
  });
}

test('all missing commands are named together', () => {
  const result = runGate({ withoutMany: ['gcc', 'node', 'tsc'] });
  assert.equal(result.status, 1);
  for (const tool of ['gcc', 'node', 'tsc']) {
    assert.ok(result.stderr.includes(`MISSING TOOL: ${tool}`), result.stderr);
  }
});

test('failing rustup', () => {
  expectFailure({ rustupFails: true }, 'cannot list installed Rust targets');
});

test('missing rustfmt component', () => {
  expectFailure({ missingComponent: 'fmt' }, 'MISSING TOOL: Rust component rustfmt');
});

test('missing clippy component', () => {
  expectFailure({ missingComponent: 'clippy' }, 'MISSING TOOL: Rust component clippy');
});

for (const name of [
  'Python module pytest', 'Python module pip', 'Python module venv', 'Python module mpmath',
  'Perl module FFI::Platypus=2.00', 'Perl module Test2::V0',
  'R package testthat', 'R package codetools',
  'Node package @types/node', 'Node package typescript-eslint',
]) {
  test(`missing ${name}`, () => {
    expectFailure({ moduleMissing: name }, `MISSING TOOL: ${name}`);
  });
}

test('complete preflight reaches the first check without demanding Python maturin or build', () => {
  const result = runGate();
  const out = `${result.stdout ?? ''}${result.stderr ?? ''}`;
  assert.equal(result.status, 73, out);
  assert.equal(out.includes('MISSING TOOL:'), false, out);
});

test('gnatcheck own tool folder is searched before preflight', () => {
  const result = runGate({ ownGnatcheck: true });
  const out = `${result.stdout ?? ''}${result.stderr ?? ''}`;
  assert.equal(result.status, 73, out);
  assert.equal(out.includes('MISSING TOOL:'), false, out);
});

test('sourced prerequisite function reports all requested missing commands', () => {
  const result = spawnSync('/bin/bash', ['-c',
    'source "$1"; require_tools absent_gate_tool_one absent_gate_tool_two', 'bash', gate], {
    env: { HOME: tmpdir(), PATH: '' }, encoding: 'utf8', timeout: 5000,
  });
  assert.equal(result.status, 1, result.stderr);
  assert.equal(result.stderr, 'MISSING TOOL: absent_gate_tool_one\nMISSING TOOL: absent_gate_tool_two\n');
});

for (const [folder, tool] of [['kotlin', 'kotlinc'], ['php', 'php'], ['swift', 'swift'], ['vb', 'dotnet']]) {
  test(`${folder} standalone gate fails for missing ${tool}`, () => {
    const result = spawnSync('/bin/bash', [join(root, folder, 'gate.sh')], {
      env: { HOME: tmpdir(), PATH: '' }, encoding: 'utf8', timeout: 5000,
    });
    assert.equal(result.status, 1, result.stderr);
    assert.ok(`${result.stdout}${result.stderr}`.includes(`MISSING TOOL: ${tool}`));
  });
}

test('gate scripts contain no missing-tool SKIPPED diagnostics', () => {
  for (const path of ['tools/gate.sh', 'tools/lint.sh', 'kotlin/gate.sh', 'php/gate.sh', 'swift/gate.sh', 'vb/gate.sh',
    ...readdirSync(join(root, 'tools/gate.d')).filter((name) => name.endsWith('.sh')).map((name) => `tools/gate.d/${name}`)]) {
    assert.doesNotMatch(readFileSync(join(root, path), 'utf8'), /SKIPPED/, path);
  }
});

function runPins(dir) {
  return spawnSync('/bin/bash', ['-c', 'source "$1"; check_workflow_pins "$2"', 'bash', gate, dir], {
    encoding: 'utf8',
    timeout: 5000,
  });
}

test('pin check: an unpinned uses line fails', () => {
  const base = mkdtempSync(join(tmpdir(), 'gate-pins-'));
  try {
    writeFileSync(join(base, 'ci.yml'), 'steps:\n  - uses: actions/checkout@v4\n');
    const result = runPins(base);
    const out = `${result.stdout ?? ''}${result.stderr ?? ''}`;
    assert.equal(result.status, 1, out);
    assert.ok(out.includes('gate: ERROR:'), out);
    assert.ok(out.includes('not pinned'), out);
  } finally {
    rmSync(base, { recursive: true, force: true });
  }
});

test('pin check: a pinned uses line passes', () => {
  const base = mkdtempSync(join(tmpdir(), 'gate-pins-'));
  try {
    writeFileSync(join(base, 'ci.yml'), `steps:\n  - uses: actions/checkout@${HASH} # v4\n`);
    const result = runPins(base);
    assert.equal(result.status, 0, `${result.stdout ?? ''}${result.stderr ?? ''}`);
  } finally {
    rmSync(base, { recursive: true, force: true });
  }
});

test('pin check: a pinned action subpath passes', () => {
  const base = mkdtempSync(join(tmpdir(), 'gate-pins-'));
  try {
    const line = `        uses: owner/repo/path@${HASH} # v1`;
    writeFileSync(join(base, 'ci.yml'), `steps:\n${line}\n`);
    const result = runPins(base);
    assert.equal(result.status, 0, `${result.stdout ?? ''}${result.stderr ?? ''}`);
  } finally {
    rmSync(base, { recursive: true, force: true });
  }
});

test('pin check: a hash without a tag comment fails', () => {
  const base = mkdtempSync(join(tmpdir(), 'gate-pins-'));
  try {
    writeFileSync(join(base, 'w.yml'), `      - uses: actions/checkout@${HASH}\n`);
    assert.equal(runPins(base).status, 1);
  } finally {
    rmSync(base, { recursive: true, force: true });
  }
});

test('pin check: a folder without a workflow passes', () => {
  const base = mkdtempSync(join(tmpdir(), 'gate-pins-'));
  try {
    assert.equal(runPins(base).status, 0);
  } finally {
    rmSync(base, { recursive: true, force: true });
  }
});

test('pin check: a missing workflows folder passes', () => {
  const base = mkdtempSync(join(tmpdir(), 'gate-pins-'));
  try {
    assert.equal(runPins(join(base, 'missing')).status, 0);
  } finally {
    rmSync(base, { recursive: true, force: true });
  }
});

test('pin check: the workflows of this repository pass', () => {
  const result = runPins(join(root, '.github', 'workflows'));
  assert.equal(result.status, 0, `${result.stdout ?? ''}${result.stderr ?? ''}`);
});

test('named steps keep no skip path for a missing tool or Rust target', () => {
  const text = readFileSync(gate, 'utf8');
  assert.equal(text.includes('have()'), false);
  assert.equal(text.includes('rustup target list | grep'), false);
  assert.equal(text.includes('SKIPPED: rust target'), false);
  const skips = text.split('\n').filter((line) => line.includes('SKIPPED'));
  assert.deepEqual(skips, []);
});

function runRelease(citation, zenodo) {
  const text = readFileSync(gate, 'utf8');
  const heading = 'step "release files: CITATION.cff and .zenodo.json"\n';
  const start = text.indexOf(heading);
  assert.notEqual(start, -1, 'release metadata gate step must exist');
  const end = text.indexOf('\nstep "', start + heading.length);
  assert.notEqual(end, -1, 'release check must precede another gate step');
  const script = text.slice(start + heading.length, end);
  assert.ok(script.includes('python3 -I'));
  const base = mkdtempSync(join(tmpdir(), 'gate-release-'));
  try {
    writeFileSync(join(base, 'CITATION.cff'), citation);
    writeFileSync(join(base, '.zenodo.json'), zenodo);
    return spawnSync('/bin/bash', ['-euc', script], {
      cwd: base, encoding: 'utf8', timeout: 5000,
    });
  } finally {
    rmSync(base, { recursive: true, force: true });
  }
}

test('release check: real metadata passes with blank owner fields', () => {
  const result = runRelease(
    readFileSync(join(root, 'CITATION.cff'), 'utf8'),
    readFileSync(join(root, '.zenodo.json'), 'utf8'),
  );
  assert.equal(result.status, 0, `${result.stdout ?? ''}${result.stderr ?? ''}`);
});

for (const field of ['doi', 'date-released', 'orcid']) {
  test(`release check: filled citation ${field} fails`, () => {
    const citation = readFileSync(join(root, 'CITATION.cff'), 'utf8');
    const zenodo = readFileSync(join(root, '.zenodo.json'), 'utf8');
    const result = runRelease(`${citation}\n${field}: "filled"\n`, zenodo);
    assert.equal(result.status, 1, `${result.stdout ?? ''}${result.stderr ?? ''}`);
  });
}

for (const field of ['doi', 'publication_date', 'orcid', 'title', 'license']) {
  test(`release check: incorrect Zenodo ${field} fails`, () => {
    const citation = readFileSync(join(root, 'CITATION.cff'), 'utf8');
    const zenodo = JSON.parse(readFileSync(join(root, '.zenodo.json'), 'utf8'));
    if (field === 'orcid') zenodo.creators[0].orcid = 'filled';
    else zenodo[field] = 'filled';
    const result = runRelease(citation, JSON.stringify(zenodo));
    assert.equal(result.status, 1, `${result.stdout ?? ''}${result.stderr ?? ''}`);
  });
}

test('release check: explicit empty citation owner fields pass', () => {
  const citation = readFileSync(join(root, 'CITATION.cff'), 'utf8');
  const zenodo = readFileSync(join(root, '.zenodo.json'), 'utf8');
  const result = runRelease(`${citation}\norcid: ""\ndoi: ""\ndate-released: ""\n`, zenodo);
  assert.equal(result.status, 0, `${result.stdout ?? ''}${result.stderr ?? ''}`);
});

test('release check: nested author ORCID fails', () => {
  const citation = readFileSync(join(root, 'CITATION.cff'), 'utf8');
  const zenodo = readFileSync(join(root, '.zenodo.json'), 'utf8');
  const result = runRelease(citation.replace('authors:', 'authors:\n  - orcid: "filled"'), zenodo);
  assert.equal(result.status, 1, `${result.stdout ?? ''}${result.stderr ?? ''}`);
});

for (const [field, value] of [['cff-version', '1.1.0'], ['title', '""'], ['license', '"MIT"']]) {
  test(`release check: incorrect citation ${field} fails`, () => {
    const citation = readFileSync(join(root, 'CITATION.cff'), 'utf8');
    const zenodo = readFileSync(join(root, '.zenodo.json'), 'utf8');
    const changed = citation.replace(new RegExp(`^${field}:.*$`, 'm'), `${field}: ${value}`);
    assert.equal(runRelease(changed, zenodo).status, 1);
  });
}

test('release check: malformed Zenodo JSON fails', () => {
  const citation = readFileSync(join(root, 'CITATION.cff'), 'utf8');
  assert.equal(runRelease(citation, '{').status, 1);
});

const IMAGE_DIGEST = 'ghcr.io/ricemath/ricemath-gate@sha256:ad930e5e98f76171649eafdd00cad7a1fdb547d96f7a3e5f65a85d20c2404bc9';

test('CI runs the gate in the shared image, setup, prerequisite tests, and the offline gate in order', () => {
  const workflow = readFileSync(join(root, '.github/workflows/ci.yml'), 'utf8');
  for (const line of ['name: gate', 'on:', '  contents: read', '  gate:', '    runs-on: ubuntu-24.04']) {
    assert.ok(workflow.split('\n').includes(line), line);
  }
  const runs = workflow.split('\n').filter((line) => line.trim().startsWith('- run:'));
  assert.deepEqual(runs.map((line) => line.trim()), [
    '- run: git config --global --add safe.directory "$GITHUB_WORKSPACE"',
    '- run: bash .github/workflows/gate-setup.sh',
    '- run: node --test .github/workflows/gate-prerequisites.mjs',
    '- run: nice -n 10 tools/gate.sh',
  ]);
  assert.equal(workflow.includes('rust-toolchain'), false, 'CI must not install Rust');
  assert.equal(workflow.includes('setup-node'), false, 'CI must not install Node');
});

test('CI job uses the shared gate image by its sha256 digest', () => {
  const workflow = readFileSync(join(root, '.github/workflows/ci.yml'), 'utf8');
  assert.ok(workflow.split('\n').includes('    container:'), 'job must declare a container');
  assert.ok(workflow.split('\n').includes(`      image: ${IMAGE_DIGEST}`), 'job must use the digest of the gate image');
  assert.equal(/ricemath-gate:(?!@sha256:[0-9a-f]{64})/.test(workflow), false, 'image must not be a tag');
});

test('CI checkout keeps full history and marks the workspace safe', () => {
  const workflow = readFileSync(join(root, '.github/workflows/ci.yml'), 'utf8');
  const lines = workflow.split('\n');
  const checkout = lines.indexOf('      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1');
  assert.notEqual(checkout, -1, 'checkout line must be pinned');
  assert.equal(lines[checkout + 1], '        with:');
  assert.equal(lines[checkout + 2], '          fetch-depth: 0');
  assert.ok(lines.includes('      - run: git config --global --add safe.directory "$GITHUB_WORKSPACE"'));
});

test('gate-setup.sh installs no tool and fetches only the locked manifests', () => {
  const setup = readFileSync(join(root, '.github/workflows/gate-setup.sh'), 'utf8');
  for (const pattern of [/\bapt-get\b/, /\brustup\b/, /\bpip3?\b/, /\balr\b/, /\bsudo\b/, /--global\b/, /\bdotnet\b/, /\bbrew\b/]) {
    assert.equal(pattern.test(setup), false, `setup must not run ${pattern}`);
  }
  assert.ok(setup.includes("git ls-files '*Cargo.lock'"), 'setup must fetch every tracked Cargo.lock');
  assert.ok(setup.includes('cargo fetch --locked --manifest-path "$folder/Cargo.toml"'));
});

for (const parts of [[], ['python/pyo3']]) {
  test(`CI setup fetches each tracked manifest (parts: ${parts.join(', ') || 'none'})`, () => {
    const base = mkdtempSync(join(tmpdir(), 'gate-setup-'));
    try {
      const workflows = join(base, '.github', 'workflows');
      const bin = join(base, 'bin');
      mkdirSync(workflows, { recursive: true });
      mkdirSync(bin);
      const setup = join(workflows, 'gate-setup.sh');
      writeFileSync(setup, readFileSync(join(root, '.github/workflows/gate-setup.sh')));
      for (const name of ['npm']) writeStub(bin, name, 'exit 0');
      writeStub(bin, 'cargo', 'printf "%s\\n" "$*"');
      for (const lock of ['Cargo.lock', ...parts.map((part) => `${part}/Cargo.lock`)]) {
        mkdirSync(dirname(join(base, lock)), { recursive: true });
        writeFileSync(join(base, lock), '');
        writeFileSync(join(base, lock.replace('Cargo.lock', 'Cargo.toml')), '');
      }
      assert.equal(spawnSync('git', ['init', '-q'], { cwd: base }).status, 0);
      assert.equal(spawnSync('git', ['add', '-A'], { cwd: base }).status, 0);
      const result = spawnSync('/bin/bash', [setup], {
        env: { ...process.env, PATH: `${bin}:${process.env.PATH}`, RICEMATH_JS_TOOLS: join(base, 'js') },
        encoding: 'utf8', timeout: 5000,
      });
      assert.equal(result.status, 0, `${result.stdout ?? ''}${result.stderr ?? ''}`);
      assert.deepEqual(result.stdout.trim().split('\n'), [
        'fetch --locked --manifest-path ./Cargo.toml',
        ...parts.map((part) => `fetch --locked --manifest-path ${part}/Cargo.toml`),
      ]);
    } finally {
      rmSync(base, { recursive: true, force: true });
    }
  });
}

function packageStep() {
  const text = readFileSync(gate, 'utf8');
  const heading = 'step "crates.io package: file list and size"\n';
  const start = text.indexOf(heading);
  assert.notEqual(start, -1, 'crates.io package gate step must exist');
  assert.ok(start > text.indexOf('step "release files: CITATION.cff and .zenodo.json"'));
  const end = text.indexOf('\nstep "', start + heading.length);
  assert.notEqual(end, -1, 'crates.io package check must precede another gate step');
  const script = text.slice(start + heading.length, end);
  assert.ok(script.includes('python3 -I'));
  return script;
}

let repositoryList;
function realPackageList() {
  if (repositoryList === undefined) {
    const result = spawnSync('cargo', ['package', '--list', '--allow-dirty', '--offline'], {
      cwd: root, encoding: 'utf8', timeout: 50000,
    });
    assert.equal(result.status, 0, `${result.stdout ?? ''}${result.stderr ?? ''}`);
    repositoryList = result.stdout.split('\n').filter((line) => line.trim() !== '');
  }
  return repositoryList;
}

function runPackage(paths, cargoStatus = 0) {
  const script = packageStep();
  const base = mkdtempSync(join(tmpdir(), 'gate-package-'));
  try {
    const bin = join(base, 'bin');
    const work = join(base, 'work');
    mkdirSync(bin);
    mkdirSync(work);
    writeFileSync(join(base, 'list.txt'), paths.map((path) => `${path}\n`).join(''));
    writeStub(bin, 'cargo', `cat '${join(base, 'list.txt')}'\nexit ${cargoStatus}`);
    const result = spawnSync('/bin/bash', ['-euc', script], {
      cwd: work,
      env: { ...process.env, PATH: `${bin}:${process.env.PATH}` },
      encoding: 'utf8',
      timeout: 5000,
    });
    return { status: result.status, out: `${result.stdout ?? ''}${result.stderr ?? ''}` };
  } finally {
    rmSync(base, { recursive: true, force: true });
  }
}

test('crates.io package check: the list of this repository passes', () => {
  const paths = realPackageList();
  const { status, out } = runPackage(paths);
  assert.equal(status, 0, out);
  assert.ok(out.includes(`crates.io package: ${paths.length} files, archive `), out);
});

test('crates.io package check: an extra path fails and is named', () => {
  const { status, out } = runPackage([...realPackageList(), 'tools/gate.sh']);
  assert.equal(status, 1, out);
  assert.ok(out.includes('gate: ERROR: crates.io package: path not allowed'), out);
  assert.ok(out.includes('tools/gate.sh'), out);
});

test('crates.io package check: a list without LICENSE-MIT fails', () => {
  const { status, out } = runPackage(realPackageList().filter((path) => path !== 'LICENSE-MIT'));
  assert.equal(status, 1, out);
  assert.ok(out.includes('required file not in the package: LICENSE-MIT'), out);
});

test('crates.io package check: a failing cargo fails', () => {
  const { status, out } = runPackage(realPackageList(), 1);
  assert.equal(status, 1, out);
  assert.ok(out.includes('cargo package --list failed'), out);
});

function releaseBlock(workflow, name) {
  const start = workflow.indexOf(`  ${name}:\n`);
  assert.notEqual(start, -1, `job ${name} must exist`);
  const rest = workflow.slice(start + 1);
  const end = rest.search(/\n  [a-z-]+:\n/);
  return end === -1 ? workflow.slice(start) : workflow.slice(start, start + 1 + end);
}

function assertReleaseWorkflow(workflow) {
  const lines = workflow.split('\n');
  // Given the release workflow, when checked, then it uses trusted publishing with no stored token.
  assert.equal(workflow.includes('secrets.'), false, 'release.yml has no secrets reference');
  const top = lines.filter((line) => /^[a-z]/.test(line));
  assert.deepEqual(top, ['name: release', 'on:', 'permissions:', 'env:', 'jobs:']);
  const on = lines.slice(lines.indexOf('on:') + 1, lines.indexOf('permissions:')).filter((line) => line !== '');
  assert.deepEqual(on, ['  push:', '    tags: ["v*"]', '  workflow_dispatch:']);
  const check = releaseBlock(workflow, 'check');
  const publish = releaseBlock(workflow, 'publish-crate');
  assert.ok(check.includes('cargo test --workspace --locked --release'));
  assert.equal(check.includes('tools/gate.sh'), false, 'the check job does not run tools/gate.sh');
  assert.equal(check.includes('id-token'), false, 'id-token is not in the check job');
  assert.ok(publish.includes('    needs: check\n'));
  assert.ok(publish.includes("    if: startsWith(github.ref, 'refs/tags/v')\n"));
  assert.ok(publish.includes('    environment: crates-io\n'));
  assert.ok(publish.includes('      id-token: write\n'));
  assert.equal((workflow.match(/id-token: write/g) ?? []).length, 1);
  const tokenLines = lines.filter((line) => line.includes('CARGO_REGISTRY_TOKEN'));
  assert.deepEqual(tokenLines, ['          CARGO_REGISTRY_TOKEN: ${{ steps.auth.outputs.token }}']);
  const publishSteps = publish.split(/\n(?=      - )/).slice(1);
  const cargoPublish = publishSteps.filter((step) => step.includes('run: cargo publish --locked'));
  assert.equal(cargoPublish.length, 1);
  assert.ok(cargoPublish[0].includes('CARGO_REGISTRY_TOKEN: ${{ steps.auth.outputs.token }}'));
  assert.ok(cargoPublish[0].includes("if: steps.exists.outputs.found == 'false'"));
  assert.equal((workflow.match(/cargo publish/g) ?? []).length, 1);
  assert.ok(publish.includes('id: exists'));
  assert.ok(publish.includes('curl -sf "https://index.crates.io/${LIB_CRATE_INDEX_PATH}"'));
  const uses = lines.filter((line) => /^\s*(-\s*)?uses:/.test(line));
  assert.equal(uses.length, 8);
  for (const line of uses) assert.match(line, /@[0-9a-f]{40} # \S+$/, line);
}

test('release workflow: tag trigger, trusted publishing, pinned actions', () => {
  // Given the release workflow, when checked, then it has the trusted publishing contract.
  assertReleaseWorkflow(readFileSync(join(root, '.github/workflows/release.yml'), 'utf8'));
});

test('release workflow: a secrets reference fails', () => {
  // Given a stored token in the publish step, when checked, then the release workflow is rejected.
  const workflow = readFileSync(join(root, '.github/workflows/release.yml'), 'utf8');
  const mutated = workflow.replace('${{ steps.auth.outputs.token }}', '${{ secrets.CARGO_REGISTRY_TOKEN }}');
  assert.notEqual(mutated, workflow);
  assert.throws(() => assertReleaseWorkflow(mutated), assert.AssertionError);
});

test('release workflow: id-token write in the check job fails', () => {
  // Given id-token moved to the check job, when checked, then the release workflow is rejected.
  const workflow = readFileSync(join(root, '.github/workflows/release.yml'), 'utf8');
  const mutated = workflow
    .replace('      id-token: write\n', '')
    .replace('    runs-on: ubuntu-24.04\n    steps:', '    runs-on: ubuntu-24.04\n    permissions:\n      id-token: write\n    steps:');
  assert.notEqual(mutated, workflow);
  assert.throws(() => assertReleaseWorkflow(mutated), assert.AssertionError);
});

test('release workflow: a removed crates-io environment fails', () => {
  // Given the environment removed from publish-crate, when checked, then the release workflow is rejected.
  const workflow = readFileSync(join(root, '.github/workflows/release.yml'), 'utf8');
  const mutated = workflow.replace('    environment: crates-io\n', '');
  assert.notEqual(mutated, workflow);
  assert.throws(() => assertReleaseWorkflow(mutated), assert.AssertionError);
});

// The tools that tools/gate.sh requires come from the shared gate image; the setup installs none.
test('CI installs the Excel tools in the prefix used by the offline gate', () => {
  const setup = readFileSync(join(root, '.github/workflows/gate-setup.sh'), 'utf8');
  const gateText = readFileSync(gate, 'utf8');
  const prefix = 'JS_TOOLS="${RICEMATH_JS_TOOLS:-$HOME/.local/share/ricemath-js-tools}"';
  assert.ok(setup.includes(prefix), 'setup must use the Excel tool prefix');
  assert.ok(gateText.includes(prefix), 'gate must use the same Excel tool prefix');
  assert.ok(setup.includes('npm install --prefix "$JS_TOOLS" --no-save --package-lock=false'));
  for (const dependency of [
    'typescript@5.9.3', 'eslint@9.39.5', 'typescript-eslint@8.74.0',
    'prettier@3.10.2', '@types/node@22.20.7',
  ]) assert.ok(setup.includes(dependency), `setup lacks ${dependency}`);
  assert.equal(gateText.includes('npm install'), false, 'the gate must stay offline');
});

// Given the platform workflows, when checked, then they own their jobs and use portable runners.
test('platform workflows own jobs and use portable runners and pinned actions', () => {
  const folder = join(root, '.github/workflows');
  for (const name of readdirSync(folder).filter((file) => /\.yml(?:\.new)?$/.test(file))) {
    assert.ok(name.endsWith('.yml'), `unfinished workflow: ${name}`);
    const text = readFileSync(join(folder, name), 'utf8');
    assert.doesNotMatch(text, /macos-1[34](?!\d)|-march=native|target-cpu=native/);
    for (const line of text.split('\n').filter((item) => /^\s*(?:-\s*)?uses:/.test(item))) {
      assert.doesNotMatch(line, /\.github\/workflows\//);
      assert.match(line, /@[0-9a-f]{40} # \S+$/);
    }
  }
});

const platformValues = {
  LIB_CRATE: 'ricemath-aero-basic',
  LIB_CAPI_PACKAGE: 'ricemath-aero-basic-capi',
  LIB_CAPI_FILE: 'ricemath_aero_basic_capi',
  LIB_HEADER: 'ricemath_aerobasic.h',
  LIB_WASM_PACKAGE: 'ricemath-aero-basic-wasm',
  LIB_PYTHON_PACKAGE: 'pyrmathaerobasic',
  LIB_REPLAY_EXAMPLE: 'fixture_results',
};

const capiTests = "'airspeed atmosphere general naca6_thickness naca_families replay mutants_1_text_error mutants_6_solve x38_boundary_layer'";

// Given the pinned template, when adapted, then the C and platform jobs keep its contents.
test('platform and C workflows match the template outside library env values', () => {
  for (const name of ['release-ci.yml', 'c-release.yml']) {
    const template = readFileSync(join(root, 'docs/sources/ci-template', name), 'utf8');
    let expected = template.replace(/^  (LIB_\w+): .+$/gm,
      (line, key) => key in platformValues ? `  ${key}: ${platformValues[key]}`
        : key === 'LIB_CAPI_TESTS' ? line.replace(/: .*$/, `: ${capiTests}`) : line);
    if (name === 'c-release.yml') {
      // The only local addition: the optional uncertainty header goes into each C archive.
      const header = `  LIB_HEADER: ${platformValues.LIB_HEADER}\n`;
      const copy = '          cp capi/include/"$LIB_HEADER" "$package/include/"\n';
      assert.ok(expected.includes(header) && expected.includes(copy));
      expected = expected
        .replace(header, `${header}  LIB_UNCERTAIN_HEADER: ricemath_aero_basic_uncertain.h\n`)
        .replace(copy, `${copy}          cp capi/include/"$LIB_UNCERTAIN_HEADER" "$package/include/"\n`);
    }
    const actual = readFileSync(join(root, '.github/workflows', name), 'utf8');
    if (name === 'release-ci.yml') {
      assert.equal(actual, expected);
      continue;
    }
    // Owner decision D214: the C archives add Windows on ARM64 and processor levels. Each template
    // line stays, in order, except the lines that these additions change.
    const changed = [
      /^        if: runner\.os [!=]= 'Windows'$/,
      /-requires Microsoft\.VisualStudio\.Component\.VC\.Tools\.x86\.x64/,
      /VsDevCmd\.bat.* -arch=x64 /,
      /^          name: c-archive-\$\{\{ matrix\.target \}\}$/,
      /-eq 5$/,
      /^          for target in /,
      /gh release create/,
      /gh release upload .* --clobber$/,
    ];
    const kept = expected.split('\n').filter((line) => !changed.some((pattern) => pattern.test(line)));
    const rest = actual.split('\n');
    let at = 0;
    for (const line of kept) {
      const found = rest.indexOf(line, at);
      assert.notEqual(found, -1, `template line missing or moved: ${line}`);
      at = found + 1;
    }
  }
});

// Given the wheel template, when adapted, then its matrix stays and this library replays both layers.
test('wheel matrix follows the template and replay uses aero fixtures', () => {
  const wheel = readFileSync(join(root, '.github/workflows/wheels.yml'), 'utf8');
  const template = readFileSync(join(root, 'docs/sources/ci-template/wheels.yml'), 'utf8');
  const matrix = (text) => text.split('      matrix:\n')[1].split('    steps:\n')[0];
  assert.equal(matrix(wheel), matrix(template));
  assert.doesNotMatch(wheel, /\broots\b|catalog|wheel_replay\.py/);
  assert.equal((wheel.match(/for test in test_wheel.py test_replay.py test_api.py; do/g) ?? []).length, 2);
  // Two wheel builds, the source package job and the free-threaded job each make a results file.
  assert.equal((wheel.match(/export RICEMATH_AERO_BASIC_RESULTS=/g) ?? []).length, 4);
  assert.equal((wheel.match(/> "\$RICEMATH_AERO_BASIC_RESULTS"/g) ?? []).length, 4);
  for (const [key, value] of Object.entries(platformValues)) {
    if (key === 'LIB_CRATE' || key === 'LIB_HEADER') continue;
    assert.ok(wheel.includes(`  ${key}: ${value}\n`), key);
  }
});

// Given the copied guide, when read, then it records each library value and the template revision.
test('CI guide records aero values and the pinned template revision', () => {
  const guide = readFileSync(join(root, 'docs/ci-template.md'), 'utf8');
  assert.ok(guide.includes('15fc77b485c44db343662499f8178473234f911f'));
  for (const [key, value] of Object.entries(platformValues)) {
    assert.ok(guide.includes(`| \`${key}\` | \`${value}\` |`), key);
  }
});

// Given the Maven workflow, when read, then publishing requires a pushed version tag.
test('Maven workflow publishes only version tags with pinned local job steps', () => {
  const text = readFileSync(join(root, '.github/workflows/maven.yml'), 'utf8');
  assert.match(text, /tags: \['v\*'\]/);
  assert.match(text, /workflow_dispatch:/);
  const publish = text.split('\n  publish:\n')[1];
  assert.match(publish, /if: github.event_name == 'push' && startsWith\(github.ref, 'refs\/tags\/v'\)/);
  assert.match(publish, /environment: maven-central/);
  for (const line of text.split('\n').filter((item) => /^\s*- uses:/.test(item))) {
    assert.match(line, /@[0-9a-f]{40} # \S+$/);
    assert.doesNotMatch(line, /uses: ricemath\/|\.github\/workflows\//);
  }
});

// Given the NuGet workflow, when read, then it builds and replays the package, publishes nothing and pins every action.
test('NuGet workflow builds the package, has no publish job or secret and pins actions', () => {
  const text = readFileSync(join(root, '.github/workflows/nuget.yml'), 'utf8');
  assert.match(text, /tags: \['v\*'\]/);
  assert.match(text, /branches: \['nuget\/\*\*'\]/);
  assert.match(text, /workflow_dispatch:/);
  assert.doesNotMatch(text, /\n  publish:\n/);
  assert.doesNotMatch(text, /secrets\.|NUGET_API_KEY|environment:|id-token|dotnet nuget push/);
  assert.match(text, /permissions:\n  contents: read\n/);
  assert.doesNotMatch(text, /(?:write|admin)\b/);
  assert.match(text, /name: nuget-package/);
  assert.match(text, /path: target\/csharp\/pkg\/\*\.nupkg/);
  const pack = text.split('\n  package:\n')[1];
  assert.match(pack, /os: \[ubuntu-24\.04, ubuntu-24\.04-arm, macos-15-intel, macos-15, windows-2025\]/);
  assert.match(pack, /bash csharp\/pack\.sh target\/csharp\/native/);
  const uses = text.split('\n').filter((item) => /^\s*(- )?uses:/.test(item));
  assert.ok(uses.length > 0);
  for (const line of uses) {
    assert.match(line, /@[0-9a-f]{40} # \S+$/);
    assert.doesNotMatch(line, /uses: ricemath\/|\.github\/workflows\//);
  }
});

// Given the C runner matrix, when packaging and replaying Java, then all matching platforms run.
test('Maven workflow replays the packaged jar with repository fixtures on every C runner', () => {
  const text = readFileSync(join(root, '.github/workflows/maven.yml'), 'utf8');
  const c = readFileSync(join(root, '.github/workflows/c-release.yml'), 'utf8');
  const pairs = (value) => [...value.matchAll(/- target: (\S+)\n\s+os: (\S+)/g)]
    .map((match) => match.slice(1));
  // The C matrix repeats a target for each processor level; the jar replay has no Windows ARM64 runner.
  const unique = (list) => list.filter((pair, index) => list.findIndex((other) => other[0] === pair[0]) === index);
  const cPairs = unique(pairs(c)).filter(([target]) => target !== 'aarch64-pc-windows-msvc');
  assert.deepEqual(pairs(text), cPairs);
  const replay = text.split('\n  replay:\n')[1].split('\n  publish:\n')[0];
  for (const [, os] of cPairs) assert.ok(replay.includes(os), os);
  assert.match(replay, /uses: actions\/checkout@[0-9a-f]{40}/);
  assert.match(replay, /unset RICEMATH_AERO_BASIC_LIB/);
  assert.match(replay, /com\.ricemath\.aerobasic\.ReplayTest/);
  assert.doesNotMatch(replay, /-Dricemath\.aero-basic\.lib=|-Djava\.library\.path=/);
  const publish = text.split('\n  publish:\n')[1];
  assert.match(publish, /uses: actions\/setup-java@[0-9a-f]{40}/);
  assert.doesNotMatch(publish, /JAVA_HOME_\d+_(?:X64|arm64)/);
  assert.match(publish, /ERROR:.*secrets/);
  assert.match(publish, /already on Maven Central; nothing to publish/);
  assert.match(publish, /404/);
});

// Given the POM, when Maven builds it, then the compiler supports the declared Java release.
test('Maven POM pins a compiler plugin for Java 22', () => {
  const pom = readFileSync(join(root, 'java/pom.xml'), 'utf8');
  assert.match(pom, /<maven.compiler.release>22<\/maven.compiler.release>/);
  assert.match(pom, /<artifactId>maven-compiler-plugin<\/artifactId>\s*<version>3\.(?:1[3-9]|[2-9]\d)\.\d+<\/version>/);
});

// Given Central's response, when checking the version, then only absence permits publication.
for (const [code, status, decision] of [['200', 0, 'publish=no'], ['404', 0, 'publish=yes'], ['503', 1, '']]) {
  test(`Maven version check handles HTTP ${code} without publishing`, () => {
    const text = readFileSync(join(root, '.github/workflows/maven.yml'), 'utf8');
    const step = text.split('      - name: Check the tag and look for the version on Maven Central\n')[1]
      .split('      - uses:')[0];
    const script = step.split('        run: |\n')[1].split('\n')
      .map((line) => line.slice(10)).join('\n')
      .replace(/^code=\$\(curl .+$/m, 'code="$TEST_HTTP_STATUS"');
    assert.ok(!script.includes('curl '), 'HTTP request must be replaced in the offline test');
    const base = mkdtempSync(join(tmpdir(), 'maven-version-'));
    try {
      const output = join(base, 'output');
      writeFileSync(output, '');
      const version = readFileSync(join(root, 'java/pom.xml'), 'utf8').match(/  <version>([^<]+)</)[1];
      const result = spawnSync('/bin/bash', ['-euc', script], {
        cwd: root, encoding: 'utf8', timeout: 5000,
        env: { PATH: process.env.PATH, GITHUB_REF_NAME: `v${version}`, GITHUB_OUTPUT: output, TEST_HTTP_STATUS: code },
      });
      assert.equal(result.status, status, result.stdout + result.stderr);
      assert.equal(readFileSync(output, 'utf8').trim(), decision);
      if (code === '200') assert.match(result.stdout, /already on Maven Central/);
      if (code === '503') assert.match(result.stderr, /HTTP 503; refusing to publish/);
    } finally {
      rmSync(base, { recursive: true, force: true });
    }
  });
}
