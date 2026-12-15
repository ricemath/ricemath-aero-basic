import assert from "node:assert/strict";
import { execFile } from "node:child_process";
import { readFile } from "node:fs/promises";
import { test } from "node:test";
import { promisify } from "node:util";

const run = promisify(execFile);
const path = process.env.RICEMATH_AERO_BASIC_WASM;
assert.ok(path, "RICEMATH_AERO_BASIC_WASM must name the wasm module");
const doc = await readFile("docs/excel.md", "utf8");
const marker = "<!-- expected output of excel/examples/example.ts -->\n";

/** Returns the lines of the fenced block that follows the marker or the heading `lead`. */
function block(text: string, lead: string, fence: string): string[] {
  const at = text.indexOf(lead);
  assert.ok(at >= 0, `docs/excel.md has no ${lead.trim()}`);
  const open = `\`\`\`${fence}\n`;
  const start = text.indexOf(open, at);
  assert.ok(start >= 0, `docs/excel.md has no ${fence} block after ${lead.trim()}`);
  const end = text.indexOf("\n```", start + open.length);
  assert.ok(end >= 0, "unterminated block in docs/excel.md");
  return text.slice(start + open.length, end).split("\n");
}

await test("the example output equals the block of docs/excel.md, line by line", async (): Promise<void> => {
  const { stdout } = await run(
    process.execPath,
    ["--experimental-strip-types", "excel/examples/example.ts", path],
    { encoding: "utf8" },
  );
  const got = stdout.trimEnd().split("\n");
  const want = block(doc, marker, "text");
  const count = Math.max(got.length, want.length);
  for (let i = 0; i < count; i += 1) {
    assert.equal(got[i], want[i], `docs/excel.md output line ${String(i + 1)} differs`);
  }
});

await test("the ts block of docs/excel.md equals excel/examples/example.ts", async (): Promise<void> => {
  const source = await readFile("excel/examples/example.ts", "utf8");
  const got = block(doc, "The source:", "ts");
  assert.equal(got.join("\n"), source.trimEnd());
});

await test("docs/excel.md has its sections, no TODO and names every function id", async (): Promise<void> => {
  const parsed: unknown = JSON.parse(await readFile("excel/generated/functions.json", "utf8"));
  assert.ok(typeof parsed === "object" && parsed !== null && "functions" in parsed);
  const functions = parsed.functions as { id: string }[];
  assert.ok(functions.length > 0);
  for (const item of functions) {
    assert.ok(doc.includes(`AEROBASIC.${item.id}\``), `docs/excel.md does not name ${item.id}`);
  }
  for (const section of [
    "Status",
    "Functions",
    "Errors",
    "How it works",
    "Build and sideload",
    "Lint and tests",
    "Example",
  ]) {
    assert.ok(doc.includes(`\n## ${section}\n`), `docs/excel.md has no section ${section}`);
  }
  assert.ok(!doc.includes("TODO"));
  assert.ok(doc.includes("owner steps"));
});
