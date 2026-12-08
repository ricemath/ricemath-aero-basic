# @ricemath/aero-basic

JavaScript wrapper of the WebAssembly module of the Rust crate `ricemath-aero-basic`. The package
holds the module `aero-basic.wasm`; the wrapper computes nothing, every number comes from the module.
ES module for Node 22 or later and browsers; no dependency.

```sh
npm install @ricemath/aero-basic
```

```js
import { load, AeroBasicError } from '@ricemath/aero-basic';

const m = await load(); // no argument: loads the packaged aero-basic.wasm
console.log(m.version);
console.log(m.f64.naca4Thickness(0.12, 0.3, 0)); // half thickness at x = 0.3
try {
  m.f64.naca4Thickness(0, 0.3, 0);
} catch (e) {
  if (e instanceof AeroBasicError) console.log(e.code, e.input);
}
```

`load(bytes)` with the bytes of a module, or with a `WebAssembly.Module`, also works.

Documentation: [docs/wasm.md](https://github.com/ricemath/ricemath-aero-basic-rust/blob/HEAD/docs/wasm.md).

## Licence

MIT OR Apache-2.0, at your option (`LICENSE-MIT`, `LICENSE-APACHE`, `NOTICE`).
