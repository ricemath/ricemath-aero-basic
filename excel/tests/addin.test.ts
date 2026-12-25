import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { cpSync, mkdtempSync, readFileSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { test } from "node:test";

const excel = join(import.meta.dirname, "..");
const tool = join(excel, "tools/addin.mjs");
const run = (...args: string[]): { status: number | null; stderr: string } =>
  spawnSync("node", [tool, ...args], { encoding: "utf8" });

await test("functions.json holds 105 functions and --check passes", (): void => {
  assert.equal(run("functions-json", "--check").status, 0);
  const doc = JSON.parse(readFileSync(join(excel, "generated/functions.json"), "utf8")) as {
    functions: unknown[];
  };
  assert.equal(doc.functions.length, 105);
});

await test("a changed @param text makes --check fail and name the function", (): void => {
  const dir = mkdtempSync(join(tmpdir(), "addin-"));
  cpSync(join(excel, "src"), dir, { recursive: true });
  const file = join(dir, "functions.ts");
  const text = readFileSync(file, "utf8").replace("@param t ", "@param t Changed text. ");
  writeFileSync(file, text);
  const result = run("functions-json", "--check", "--src", dir);
  assert.notEqual(result.status, 0);
  assert.match(result.stderr, /NACA4_THICKNESS/);
});

await test("check-manifest passes, and fails for a wrong namespace or a missing resource", (): void => {
  assert.equal(run("check-manifest").status, 0);
  const dir = mkdtempSync(join(tmpdir(), "addin-"));
  const xml = readFileSync(join(excel, "manifest.xml"), "utf8");
  const bad = join(dir, "bad.xml");
  writeFileSync(bad, xml.replace('"AEROBASIC"', '"OTHER"'));
  const space = run("check-manifest", "--manifest", bad);
  assert.notEqual(space.status, 0);
  assert.match(space.stderr, /namespace/);
  writeFileSync(bad, xml.replace("excel/src/register.js", "excel/src/missing.js"));
  const url = run("check-manifest", "--manifest", bad);
  assert.notEqual(url.status, 0);
  assert.match(url.stderr, /missing\.js/);
});

await test("the map of register.ts holds every id of functions.json and no other", (): void => {
  const doc = JSON.parse(readFileSync(join(excel, "generated/functions.json"), "utf8")) as {
    functions: { id: string }[];
  };
  const source = readFileSync(join(excel, "src/register.ts"), "utf8");
  const body = /FUNCTION_MAP[\s\S]*?>> = \{([\s\S]*?)\n\};/.exec(source)?.[1] ?? "";
  const keys = [...body.matchAll(/^\s+(\w+): (?:u?fns|air)\./gm)].map((m) => m[1]);
  assert.deepEqual([...keys].sort(), doc.functions.map((f) => f.id).sort());
});

await test("expanded lattice metadata keeps six required and five optional inputs", (): void => {
  const doc = JSON.parse(readFileSync(join(excel, "generated/functions.json"), "utf8")) as {
    functions: { id: string; parameters: { name: string; options?: { optional: boolean } }[] }[];
  };
  const lattice = doc.functions.find((fn) => fn.id === "VLM_GENERAL");
  assert.ok(lattice);
  assert.equal(lattice.parameters.length, 11);
  assert.ok(lattice.parameters.slice(0, 6).every((p) => p.options === undefined));
  assert.ok(lattice.parameters.slice(6).every((p) => p.options?.optional === true));
});
