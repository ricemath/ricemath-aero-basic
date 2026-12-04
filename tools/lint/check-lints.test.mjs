// Given source markers, when the checker scans them, then reasons and counts must agree.
// Run: node --test tools/lint/check-lints.test.mjs
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import test from 'node:test';
import { fileURLToPath } from 'node:url';

const checker = join(dirname(fileURLToPath(import.meta.url)), 'check_lints.py');
const scan = `
import importlib.util
import json
import pathlib
import sys
spec = importlib.util.spec_from_file_location("check_lints", sys.argv[1])
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)
print(json.dumps(module.counts(pathlib.Path(sys.argv[2]))))
`;

function counts(source, suffix = 'rs') {
  const root = mkdtempSync(join(tmpdir(), 'lint-markers-'));
  try {
    writeFileSync(join(root, `sample.${suffix}`), source);
    const result = spawnSync('python3', ['-I', '-c', scan, checker, root], {
      encoding: 'utf8', timeout: 5000,
    });
    assert.equal(result.status, 0, result.stderr);
    return JSON.parse(result.stdout);
  } finally {
    rmSync(root, { recursive: true, force: true });
  }
}

test('direct expect counts each lint and accepts its reason', () => {
  assert.deepEqual(counts('#![expect(dead_code, clippy::panic, reason = "legacy")]'),
    [[], { 'sample.rs': 2 }]);
});

test('conditional expect counts each lint in the baseline', () => {
  assert.deepEqual(counts('#[cfg_attr(test, expect(dead_code, clippy::panic, reason = "legacy"))]'),
    [[], { 'sample.rs': 2 }]);
});

test('conditional expect without a reason fails', () => {
  const [faults, found] = counts('#[cfg_attr(test, expect(dead_code))]');
  assert.deepEqual(found, { 'sample.rs': 1 });
  assert.ok(faults.some((fault) => fault.includes('without reason')));
});

test('multiple conditional expects are all counted', () => {
  const source = '#[cfg_attr(test, expect(dead_code, reason = "a"), '
    + 'expect(clippy::panic, reason = "b"))]';
  assert.deepEqual(counts(source), [[], { 'sample.rs': 2 }]);
});

test('attribute strings do not create lint exceptions', () => {
  assert.deepEqual(counts('#[doc = "expect(dead_code)"]'), [[], {}]);
  assert.deepEqual(counts('#[cfg_attr(test, doc = "expect(dead_code)")]'), [[], {}]);
});

test('reason strings can contain brackets, parentheses, and escaped quotes', () => {
  const source = '#[cfg_attr(test, expect(dead_code, reason = "legacy [x] ) \\"quote\\""))]';
  assert.deepEqual(counts(source), [[], { 'sample.rs': 1 }]);
});

test('conditional allow is forbidden', () => {
  const [faults] = counts('#[cfg_attr(test, allow(dead_code))]');
  assert.ok(faults.some((fault) => fault.includes('allow(')));
});

for (const suffix of ['c', 'h', 'cpp', 'hpp', 'js', 'mjs', 'ts', 'go']) {
  test(`suppression markers in .${suffix} files count once each`, () => {
    const source = ['NO' + 'LINTNEXTLINE', 'NO' + 'LINT', 'cppcheck-' + 'suppress x',
      '//no' + 'lint:x'].map((marker) => `// ${marker}\n`).join('');
    assert.deepEqual(counts(source, suffix), [[], { [`sample.${suffix}`]: 4 }]);
  });
}
