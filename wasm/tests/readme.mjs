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
  '# @ricemath/aero-basic, for JavaScript and TypeScript', '## Install', '## Quick start', '## Functions',
  '## Errors', '## Number types', '## Accuracy', '## Release notes', '## Help', '## Technical notes',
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

/** The js blocks of a section that have an `// Output:` comment. @param {string} text @param {string} heading */
const outputBlocks = (text, heading) => {
  const section = text.split(`\n${heading}\n`)[1]?.split('\n## ')[0] ?? '';
  return Array.from(section.matchAll(/^```js\n([\s\S]*?)^```$/gm), (m) => m[1]).filter((b) => /\/\/ Output:/.test(b));
};

/**
 * The example of each function section: a js block, then the text block after it (both indented
 * by two spaces in the list). Returns [name, code, expected lines] triples. @param {string} text
 */
const functionExamples = (text) => {
  const section = text.split('\n## Functions\n')[1]?.split('\n## ')[0] ?? '';
  return section.split(/^### /m).slice(1).map((part) => {
    const name = part.split('\n')[0].replaceAll('`', '');
    const m = /^ {2}```js\n([\s\S]*?)^ {2}```\n\n {2}```text\n([\s\S]*?)^ {2}```/m.exec(part);
    assert.ok(m, `section ${name} has no example with a printed result`);
    const strip = (b) => b.split('\n').map((l) => l.replace(/^ {2}/, '')).join('\n').trimEnd();
    return [name, strip(m[1]), strip(m[2]).split('\n')];
  });
};

test('the sections are in order', () => {
  assert.deepEqual(headings(readme), SECTIONS);
});

test('every link starts with https:// or is a # link inside the page', () => {
  const targets = linkTargets(readme);
  assert.ok(targets.length > 0, 'README has no link');
  assert.deepEqual(targets.filter((t) => !t.startsWith('https://') && !t.startsWith('#')), []);
});

test('no line names the old repository', () => {
  checkOldName(readme);
});

test('a line that names the old repository fails the check, and the failure names the line', () => {
  const bad = `# title\nsee https://github.com/ricemath/${OLD_NAME}\n`;
  assert.throws(() => checkOldName(bad), { message: new RegExp(`line 2: see https://github.com/ricemath/${OLD_NAME}`) });
});

test('every function has its own section with an example', () => {
  const names = functionExamples(readme).map(([n]) => n);
  assert.equal(names.length, 18);
  assert.equal(new Set(names).size, 18);
  for (const part of readme.split('\n## Functions\n')[1].split('\n## ')[0].split(/^### /m).slice(1)) {
    for (const label of ['**In plain words:**', '**Call:**', '**Inputs:**', '**Result:**', '**Errors:**', '**Example:**', '**Method:**']) {
      assert.ok(part.includes(label), `${part.split('\n')[0]} lacks ${label}`);
    }
  }
});

test('the Quick start programs and the examples of the function sections print the page output', { timeout: 120_000 }, async () => {, { timeout: 60_000 }, async () => {
  const programs = outputBlocks(readme, '## Quick start');
  assert.equal(programs.length, 2, 'Quick start needs one program with a result and one with an error');
  for (const program of programs) assert.match(program, /\bload\(\)/, 'the example does not call load() with no argument');
  const examples = functionExamples(readme);
  const sectionScript = "import { load } from '@ricemath/aero-basic';\nconst m = await load();\n"
    + examples.map(([n, code]) => `console.log('@@${n}');\n{\n${code}\n}\n`).join('');
  const sectionWant = examples.flatMap(([n, , lines]) => [`@@${n}`, ...lines]);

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
    for (const program of programs) {
      const want = Array.from(program.matchAll(/^\s*\/\/ Output: (.*)$/gm), (m) => m[1]);
      await writeFile(join(app, 'example.mjs'), program);
      assert.deepEqual(run(process.execPath, ['example.mjs'], app).trimEnd().split('\n'), want);
    }
    await writeFile(join(app, 'sections.mjs'), sectionScript);
    assert.deepEqual(run(process.execPath, ['sections.mjs'], app).trimEnd().split('\n'), sectionWant);
  } finally {
    await rm(tmp, { recursive: true, force: true });
  }
});
