// Prerequisite block of tools/gate.sh: a missing tool or Rust target fails before cargo.
// Run: node --test .github/workflows/gate-prerequisites.mjs
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { mkdtempSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import test from 'node:test';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '../..');
const gate = join(root, 'tools', 'gate.sh');

const TOOLS = [
  'c++', 'cargo', 'clang-tidy', 'cppcheck', 'g++', 'gcc', 'node', 'ruff', 'rustup', 'tsc',
];
const TARGETS = ['thumbv7em-none-eabihf'];
const HASH = '0123456789abcdef0123456789abcdef01234567';

function writeStub(bin, name, body) {
  writeFileSync(join(bin, name), `#!/bin/sh\n${body}\n`, { mode: 0o755 });
}

function makeBin(base, opts) {
  const bin = join(base, 'bin');
  mkdirSync(bin);
  const listed = TARGETS.filter((target) => target !== opts.targetMissing);
  for (const tool of TOOLS) {
    if (tool === opts.without) continue;
    let body = 'exit 0';
    if (tool === 'cargo') {
      const fmtStatus = opts.missingComponent === 'fmt' ? 'exit 1' : 'exit 0';
      const clippyStatus = opts.missingComponent === 'clippy' ? 'exit 1' : 'exit 0';
      if (opts.missingComponent) {
        body = [
          `if [ "$1" = fmt ] && [ "$2" = --version ]; then ${fmtStatus}; fi`,
          `if [ "$1" = clippy ] && [ "$2" = --version ]; then ${clippyStatus}; fi`,
          'echo "unexpected cargo invocation"',
          'exit 73',
        ].join('\n');
      } else {
        body = 'echo "unexpected cargo invocation"\nexit 73';
      }
    } else if (tool === 'rustup') {
      if (opts.rustupFails) body = 'exit 9';
      else if (listed.length === 0) body = 'exit 0';
      else body = `printf '%s\\n' ${listed.map((target) => `'${target}'`).join(' ')}`;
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
  assert.ok(out.includes(`gate: ERROR: ${message}`), out);
  assert.equal(out.includes('SKIPPED'), false, out);
  assert.equal(out.includes('GATE GREEN'), false, out);
  assert.equal(out.includes('unexpected cargo invocation'), false, out);
}

for (const tool of TOOLS) {
  test(`missing tool ${tool}`, () => {
    expectFailure({ without: tool }, `required tool ${tool} is not installed`);
  });
}

for (const target of TARGETS) {
  test(`missing Rust target ${target}`, () => {
    expectFailure(
      { targetMissing: target },
      `required Rust target ${target} is not installed (rustup target add ${target})`,
    );
  });
}

test('failing rustup', () => {
  expectFailure({ rustupFails: true }, 'cannot list installed Rust targets');
});

test('missing rustfmt component', () => {
  expectFailure({ missingComponent: 'fmt' }, 'required Rust component rustfmt is not installed');
});

test('missing clippy component', () => {
  expectFailure({ missingComponent: 'clippy' }, 'required Rust component clippy is not installed');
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
  assert.deepEqual(skips, ['if [ -z "$C_FILES" ]; then echo "SKIPPED: no C files"']);
});
