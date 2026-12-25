// Add-in tool: functions-json [--check], check-manifest, build <out>. Standard library only.
import { spawnSync } from "node:child_process";
import {
  copyFileSync,
  existsSync,
  mkdirSync,
  readdirSync,
  readFileSync,
  writeFileSync,
} from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const excel = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const repo = resolve(excel, "..");
const BASE = "https://localhost:3000/";
const WASM = "ricemath_aero_basic_wasm.wasm";
// Files the build writes, relative to the output folder (the repository layout is kept).
const BUILT = [
  "excel/src/register.js",
  "excel/src/functions.html",
  "excel/generated/functions.json",
  "excel/manifest.xml",
];
const TAG = /<(\/?)([\w:.-]+)((?:\s+[\w:.-]+="[^"]*")*)\s*(\/?)>/g;

function fail(message) {
  console.error(`addin: ${message}`);
  process.exit(1);
}
function option(args, name, fallback) {
  const at = args.indexOf(name);
  return at < 0 ? fallback : (args[at + 1] ?? fail(`${name} needs a value`));
}

function splitTop(text) {
  const parts = [];
  let depth = 0;
  let start = 0;
  for (let i = 0; i < text.length; i += 1) {
    const ch = text.charAt(i);
    if ("([{<".includes(ch)) depth += 1;
    else if (")]}>".includes(ch)) depth -= 1;
    else if (ch === "," && depth === 0) {
      parts.push(text.slice(start, i));
      start = i + 1;
    }
  }
  parts.push(text.slice(start));
  return parts.map((p) => p.trim()).filter((p) => p !== "");
}
function typeOf(tsType) {
  const matrix = tsType.endsWith("[][]");
  const base = tsType.replace(/(\[\])+$/, "");
  // Cell is a number, a text or an Excel error of a _U result row.
  if (base !== "number" && base !== "Cell" && base !== "string") fail(`unsupported type ${tsType}`);
  return { type: base === "Cell" ? "any" : base, dimensionality: matrix ? "matrix" : "scalar" };
}

function parseSource(text) {
  const found = [];
  const blocks = /\/\*\*([\s\S]*?)\*\/\s*export function (\w+)\(([\s\S]*?)\)\s*:\s*([^{]+?)\s*\{/g;
  for (const m of text.matchAll(blocks)) {
    const lines = m[1].split("\n").map((l) => l.replace(/^\s*\*\s?/, "").trim());
    const tagAt = lines.findIndex((l) => l.startsWith("@customfunction"));
    if (tagAt < 0) continue;
    const id = lines[tagAt].split(/\s+/)[1] ?? fail(`${m[2]}: @customfunction has no id`);
    const description = lines.slice(0, tagAt).join(" ").trim();
    if (description === "") fail(`${id}: no description`);
    const texts = new Map();
    for (const line of lines) {
      const p = /^@param\s+(\w+)\s*(.*)$/.exec(line);
      if (p) texts.set(p[1], p[2].trim());
    }
    const parameters = splitTop(m[3]).map((decl) => {
      const [name, ...rest] = decl.split(":");
      const optional = name.trim().endsWith("?");
      const key = name.trim().replace(/\?$/, "");
      const note = texts.get(key);
      if (note === undefined || note === "") fail(`${id}: @param ${key} has no text`);
      return {
        name: key,
        description: note,
        ...typeOf(rest.join(":").trim()),
        ...(optional ? { options: { optional: true } } : {}),
      };
    });
    found.push({ id, name: id, description, parameters, result: typeOf(m[4].trim()) });
  }
  return found;
}

function generate(srcDir) {
  const all = readdirSync(srcDir)
    .filter((f) => f.endsWith(".ts"))
    .sort()
    .flatMap((f) => parseSource(readFileSync(join(srcDir, f), "utf8")));
  return `${JSON.stringify({ functions: all }, null, 2)}\n`;
}

function functionsJson(args) {
  const src = resolve(option(args, "--src", join(excel, "src")));
  const target = resolve(option(args, "--json", join(excel, "generated/functions.json")));
  const next = generate(src);
  if (!args.includes("--check")) {
    mkdirSync(dirname(target), { recursive: true });
    writeFileSync(target, next);
    return;
  }
  const have = (existsSync(target) ? readFileSync(target, "utf8") : "").split("\n");
  const want = next.split("\n");
  for (let i = 0; i < Math.max(have.length, want.length); i += 1) {
    if (have[i] === want[i]) continue;
    const owner = want
      .slice(0, i + 1)
      .reverse()
      .find((l) => l.includes('"id"'));
    const id = /"id": "(\w+)"/.exec(owner ?? "")?.[1] ?? "unknown";
    fail(
      `functions.json differs at line ${i + 1} (function ${id}): have ${have[i]} want ${want[i]}`,
    );
  }
}

function wellFormed(xml) {
  const stack = [];
  const body = xml.replace(/<!--[\s\S]*?-->/g, "").replace(/<\?[\s\S]*?\?>/g, "");
  for (const m of body.matchAll(TAG)) {
    if (m[4] === "/") continue;
    if (m[1] === "") stack.push(m[2]);
    else if (stack.pop() !== m[2]) return false;
  }
  return stack.length === 0 && !body.replace(TAG, "").includes("<");
}

function checkManifest(args) {
  const file = resolve(option(args, "--manifest", join(excel, "manifest.xml")));
  const xml = readFileSync(file, "utf8");
  if (!wellFormed(xml)) fail("manifest.xml is not well formed");
  const id = /<Id>([^<]*)<\/Id>/.exec(xml)?.[1] ?? "";
  if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(id)) {
    fail(`manifest Id is not a GUID: ${id}`);
  }
  const space = /<bt:String id="Functions\.Namespace" DefaultValue="([^"]*)"/.exec(xml)?.[1];
  if (space !== "AEROBASIC") fail(`manifest namespace is ${space}, not AEROBASIC`);
  const pkg = JSON.parse(readFileSync(join(excel, "package.json"), "utf8"));
  const version = /<Version>([^<]*)<\/Version>/.exec(xml)?.[1];
  if (version !== `${pkg.version}.0`) fail(`manifest Version ${version} is not ${pkg.version}.0`);
  const urls = [...xml.matchAll(/DefaultValue="(https?:\/\/[^"]*)"/g)].map((m) => m[1]);
  for (const url of urls) {
    const rel = url.startsWith(BASE) ? url.slice(BASE.length) : "";
    if (!BUILT.includes(rel)) fail(`manifest URL ${url} is not a file the build writes`);
  }
}

function build(args) {
  const out = resolve(args[0] ?? fail("build needs an output folder"));
  const put = (from, rel) => {
    mkdirSync(dirname(join(out, rel)), { recursive: true });
    copyFileSync(from, join(out, rel));
  };
  checkManifest([]);
  functionsJson(["--check"]);
  const tsc = spawnSync(
    "tsc",
    ["-p", join(excel, "tsconfig.json"), "--outDir", out, "--rootDir", repo],
    { stdio: "inherit" },
  );
  if (tsc.status !== 0) fail("tsc failed");
  put(join(repo, "wasm/js/aero-basic.js"), "wasm/js/aero-basic.js");
  const wasm = join(repo, "target/wasm", WASM);
  if (existsSync(wasm)) put(wasm, `excel/src/${WASM}`);
  else console.log(`SKIPPED: ${WASM} is not built`);
  put(join(excel, "src/functions.html"), "excel/src/functions.html");
  put(join(excel, "generated/functions.json"), "excel/generated/functions.json");
  put(join(excel, "manifest.xml"), "excel/manifest.xml");
  for (const rel of BUILT) if (!existsSync(join(out, rel))) fail(`build did not write ${rel}`);
}

const [command, ...rest] = process.argv.slice(2);
if (command === "functions-json") functionsJson(rest);
else if (command === "check-manifest") checkManifest(rest);
else if (command === "build") build(rest);
else fail("usage: addin.mjs functions-json [--check] | check-manifest | build <out>");
