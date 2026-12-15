import { readFile } from "node:fs/promises";

/** One `R` line of the results file of `wasm/examples/fixture_results.rs`. */
export interface ResultLine {
  type: string;
  fn: number;
  label: string;
  args: number[];
  want: number[];
  status: number;
  field: string | undefined;
}

const view = new DataView(new ArrayBuffer(8));

/** Converts 16 hex digits of f64 bits to a number. */
export function fromBits(hex: string): number {
  view.setBigUint64(0, BigInt(`0x${hex}`));
  return view.getFloat64(0);
}

/** Converts a number to 16 hex digits of its f64 bits. */
export function toBits(value: number): string {
  view.setFloat64(0, value);
  return view.getBigUint64(0).toString(16).padStart(16, "0");
}

/** A list field: `-` is none and is never parsed as hex. */
function list(field: string | undefined): number[] {
  if (field === undefined || field === "-") return [];
  return field.split(",").map(fromBits);
}

/** Reads the results file: the `R` lines and the count of the `END` line. */
export async function readResults(path: string): Promise<{ lines: ResultLine[]; end: number }> {
  const lines: ResultLine[] = [];
  let end = -1;
  for (const line of (await readFile(path, "utf8")).split("\n")) {
    if (line === "") continue;
    if (line.startsWith("END ")) {
      end = Number(line.slice(4));
      continue;
    }
    const f = line.split("\t");
    if (f[0] !== "R" || f.length !== 8) throw new Error(`bad results line: ${line}`);
    const [, type = "", fn = "", label = "", args, want, status = "", field = "-"] = f;
    const f2 = field === "-" ? undefined : field;
    lines.push({
      type,
      fn: +fn,
      label,
      args: list(args),
      want: list(want),
      status: +status,
      field: f2,
    });
  }
  return { lines, end };
}

/** Reads a fixture file: the tab fields of every row after the column line; `#` lines skipped. */
export async function readFixtureRows(path: string): Promise<string[][]> {
  const rows = (await readFile(path, "utf8"))
    .split("\n")
    .filter((line) => line !== "" && !line.startsWith("#"))
    .map((line) => line.split("\t"));
  return rows.slice(1);
}
