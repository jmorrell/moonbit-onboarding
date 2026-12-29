# Compile to WebAssembly (WasmGC)

Compile a MoonBit library to a compact WebAssembly (WasmGC) binary and call its exported functions from JavaScript.

## Prerequisites

- Install the MoonBit toolchain (`moon`, `moonc`, and `moonrun`).
- Install Node.js 22 or newer. Browser WasmGC requires Chrome 119+, Firefox 120+, or Safari 18.2+.

## Step 1: Create the Module

Create a new module named `wasm_demo` and enter its directory:

```bash
moon new wasm_demo
cd wasm_demo
```

Remove the starter `cmd/` executable directory and white-box test file that this guide does not use:

```bash
rm -rf cmd wasm_demo_wbtest.mbt
```

Keep the repository files (`.gitignore`, `LICENSE`, `README.mbt.md`).
After all steps, your source layout matches this tree:

```text
wasm_demo
├── moon.mod
├── moon.pkg
├── run.mjs
├── wasm_demo.mbt
└── wasm_demo_test.mbt
```

## Step 2: Configure `moon.mod` and `moon.pkg`

Replace `moon.mod` to set `preferred_target = "wasm-gc"`:

```{literalinclude} /sources/wasm-quickstart/moon.mod
:language: moonbit
:caption: moon.mod
```

Replace `moon.pkg` to mark the package as a foreign library:

```{literalinclude} /sources/wasm-quickstart/moon.pkg
:language: moonbit
:caption: moon.pkg
```

`pkgtype(kind: "foreign_library")` tells MoonBit to emit a linked `.wasm` module exporting functions for a host runtime.
In MoonBit 1.0, attach `#export_name("...")` directly to exported functions instead of using legacy `link.wasm-gc.exports` lists.

## Step 3: Write Exported MoonBit Functions

Replace `wasm_demo.mbt` with three exported numeric functions:

```{literalinclude} /sources/wasm-quickstart/wasm_demo.mbt
:language: moonbit
:caption: wasm_demo.mbt
```

Each `#export_name("...")` attribute publishes a non-generic `pub fn` under that exact name in the compiled `.wasm` module.
Keep exported library functions free of `println` so the binary needs no extra host imports.

## Step 4: Test the MoonBit Package

Replace `wasm_demo_test.mbt` with a black-box test:

```{literalinclude} /sources/wasm-quickstart/wasm_demo_test.mbt
:language: moonbit
:caption: wasm_demo_test.mbt
```

Run checks and tests on the `wasm-gc` target:

```bash
moon check --deny-warn --target wasm-gc
moon test --deny-warn --target wasm-gc
```

## Step 5: Build the Release `.wasm` Binary

Compile the package in release mode for `wasm-gc`:

```bash
moon build --target wasm-gc --release
```

MoonBit writes the compiled binary to:

```text
_build/wasm-gc/release/build/wasm_demo.wasm
```

Inspect the binary size:

```bash
ls -lh _build/wasm-gc/release/build/wasm_demo.wasm
```

The `wasm-gc` target uses the host garbage collector and strips unused code.
This release binary is about 275 bytes.

## Step 6: Call the Module from JavaScript

Create `run.mjs` in the module root to load and call the `.wasm` exports:

```{literalinclude} /sources/wasm-quickstart/run.mjs
:language: javascript
:caption: run.mjs
```

Run the script with Node.js:

```bash
node run.mjs
```

Expected output:

```text
add(20, 22) = 42
fib(10) = 55
clamp_score(120, 0, 100) = 100
```

In a browser, pass the same `.wasm` bytes to `WebAssembly.instantiateStreaming(fetch("wasm_demo.wasm"))`.
To pass JavaScript strings directly without copying through linear memory, enable `"use-js-builtin-string": true` in `moon.pkg`.
See [WebAssembly Linear vs. WasmGC](./wasm-vs-wasm-gc.md) for a full runnable string example.

## Next Steps

- Compare linear `wasm` with `wasm-gc` and JS string builtins in [WebAssembly Linear vs. WasmGC](./wasm-vs-wasm-gc.md).
- Read the [FFI and Wasm Exports Reference](https://docs.moonbitlang.com/en/latest/language/ffi.html) and [Package Link Options Reference](https://docs.moonbitlang.com/en/latest/toolchain/moon/package.html#link-options).
- Build a native command-line tool in [Native CLI Quickstart](./cli-quickstart.md).
- Share one package between a `js` browser app and a `native` backend in [Fullstack in One Module](./fullstack-one-project.md).
