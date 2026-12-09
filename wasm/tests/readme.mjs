// Tests wasm/js/README.md, the npm page of @ricemath/aero-basic: the section order, the links, the
// old repository name, and the first Node example. The example runs on the package as a user gets it
// (as in package.mjs: wasm/build-npm.sh, `npm pack`, offline install into a temporary folder), and
// its output must equal the `// Output:` comments. Node standard library only.
// Usage: node --test wasm/tests/readme.mjs
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { mkdir, mkdtemp, readFile, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('../../', import.meta.url));
const pkgDir = join(root, 'wasm', 'js');
const readme = await readFile(join(pkgDir, 'README.md'), 'utf8');

const OLD_NAME = 'ricemath-aero-basic-rust';
const SECTIONS = [
  '# @ricemath/aero-basic', '## Install', '## Example (Node)', '## Example (browser)', '## Functions',
  '## Errors', '## Numbers and accuracy', '## Documentation', '## Licence',
];

/** The level 1 and 2 heading lines outside code blocks. @param {string} text */
const headings = (text) => {
  let fenced = false;
  return text.split('\n').filter((line) => {
    if (line.startsWith('```')) fenced = !fenced;
    return !fenced && /^##? /.test(line);
  });
};

/** The lines that name the old repository, with their numbers. @param {string} text */
const oldNameLines = (text) => text.split('\n')
  .flatMap((line, i) => (line.includes(OLD_NAME) ? [`line ${i + 1}: ${line}`] : []));

/** @param {string} text */
const checkOldName = (text) => {
  const bad = oldNameLines(text);
  assert.equal(bad.length, 0, `README names ${OLD_NAME}:\n${bad.join('\n')}`);
};

/** The targets of inline links, reference definitions, HTML links and autolinks. @param {string} text */
const linkTargets = (text) => [
  /\]\(\s*([^)\s]*)/g,
  /^ {0,3}\[[^\]]+\]:\s*(\S+)/gm,
  /\b(?:href|src)\s*=\s*["']([^"']*)/g,
  /<([a-z][a-z0-9+.-]*:[^>\s]*)>/gi,
  /\b(http:\/\/[^\s)>'"`]+)/g,
].flatMap((re) => Array.from(text.matchAll(re), (m) => m[1]));

/** The body of the first js code block of the section. @param {string} text @param {string} heading */
const firstBlock = (text, heading) => {
  const section = text.split(`\n${heading}\n`)[1]?.split('\n## ')[0];
  assert.ok(section, `README has no section "${heading}"`);
  const block = /^```js\n([\s\S]*?)^```$/m.exec(section)?.[1];
  assert.ok(block, `section "${heading}" has no js code block`);
  return block;
};

test('the sections are in order', () => {
  assert.deepEqual(headings(readme), SECTIONS);
});

test('every link starts with https://', () => {
  const targets = linkTargets(readme);
  assert.ok(targets.length > 0, 'README has no link');
  assert.deepEqual(targets.filter((t) => !t.startsWith('https://')), []);
});

test('no line names the old repository', () => {
  checkOldName(readme);
});

test('a line that names the old repository fails the check, and the failure names the line', () => {
  const bad = `# title\nsee https://github.com/ricemath/${OLD_NAME}\n`;
  assert.throws(() => checkOldName(bad), { message: new RegExp(`line 2: see https://github.com/ricemath/${OLD_NAME}`) });
});

test('the first Node example prints the output of its comments', { timeout: 60_000 }, async () => {
  const program = firstBlock(readme, '## Example (Node)');
  const want = Array.from(program.matchAll(/^\s*\/\/ Output: (.*)$/gm), (m) => m[1]);
  assert.ok(want.length > 0, 'the example has no "// Output:" comment');
  assert.match(program, /\bload\(\)/, 'the example does not call load() with no argument');

  const tmp = await mkdtemp(join(tmpdir(), 'aero-basic-readme-'));
  /** @param {string} cmd @param {string[]} args @param {string} cwd */
  const run = (cmd, args, cwd) => {
    const r = spawnSync(cmd, args, { cwd, encoding: 'utf8', maxBuffer: 64 << 20 });
    assert.equal(r.status, 0, `${cmd} ${args.join(' ')} failed:\n${r.stdout}\n${r.stderr}`);
    return r.stdout;
  };
  try {
    run('bash', [join(root, 'wasm', 'build-npm.sh')], root);
    const packed = JSON.parse(run('npm', ['pack', '--json', '--pack-destination', tmp], pkgDir));
    const app = join(tmp, 'app');
    await mkdir(app);
    await writeFile(join(app, 'package.json'), '{"name":"app","private":true,"type":"module"}\n');
    run('npm', ['install', '--offline', '--no-audit', '--no-fund', '--no-package-lock', '--cache', join(tmp, 'cache'),
      join(tmp, packed[0].filename)], app);
    await writeFile(join(app, 'example.mjs'), program);
    assert.deepEqual(run(process.execPath, ['example.mjs'], app).trimEnd().split('\n'), want);
  } finally {
    await rm(tmp, { recursive: true, force: true });
  }
});
