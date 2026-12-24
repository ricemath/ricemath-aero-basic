import { AeroBasicError, STATUS } from "../../wasm/js/aero-basic.js";
import type { AeroBasic } from "../../wasm/js/aero-basic.js";

export type ExcelErrorCode = "#NUM!" | "#N/A" | "#VALUE!";
let current: AeroBasic | undefined;
let errorFactory = (code: ExcelErrorCode, message: string): Error =>
  new Error(`${code}: ${message}`);

export function setEngine(value: AeroBasic): void {
  current = value;
}
export function engine(): AeroBasic {
  if (current === undefined) throw new Error("Excel engine has not been initialized");
  return current;
}
export function setErrorFactory(factory: (code: ExcelErrorCode, message: string) => Error): void {
  errorFactory = factory;
}
/** An Excel error as a cell of a result row (for example #N/A in a _U row). */
export function errorCell(code: ExcelErrorCode, message: string): Error {
  return errorFactory(code, message);
}
export function call<T>(fn: () => T): T {
  try {
    return fn();
  } catch (error: unknown) {
    if (!(error instanceof AeroBasicError)) throw error;
    const kind = error.status & 255;
    const code =
      kind === STATUS.INVALID_INPUT || kind === STATUS.NOT_FINITE || kind === STATUS.BAD_STD_DEV
        ? "#NUM!"
        : "#VALUE!";
    throw errorFactory(code, error.message);
  }
}
