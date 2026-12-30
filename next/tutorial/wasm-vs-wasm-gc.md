# WebAssembly Linear vs. WasmGC

MoonBit compiles to two WebAssembly targets: `wasm` (linear memory) and `wasm-gc` (garbage-collected host types).
This guide compares both targets and shows how to pass JavaScript strings directly into WasmGC without re-encoding.

## Side-by-Side Comparison

| Feature | `wasm` (Linear Memory) | `wasm-gc` (Host GC) |
| --- | --- | --- |
| Memory and GC model | MoonBit compiles its own heap and allocator into linear memory | Host engine manages MoonBit structs and arrays as WebAssembly GC types |
| Numeric binary (`wasm_demo.wasm`) | 323 bytes | 275 bytes |
| String binary (`wasm_strings.wasm`) | 16,176 bytes | 8,505 bytes |
| Runtime support | Wasmtime, Wasmer, WASI, older browsers, and Node.js | Node.js 22+, Deno, Cloudflare Workers, Chrome 119+, Firefox 120+, Safari 18.2+ |
| JS string interop | Encode and decode through linear memory | Direct JS string passing via `use-js-builtin-string` |
| Best use cases | Standalone WASI binaries and non-JS runtimes | Browser apps, edge workers, and JS host libraries |

`moonc v1.0.0-rc2` built the binaries above with `--release` and `pkgtype(kind: "foreign_library")`.

## How Linear `wasm` Works

The `wasm` target uses standard WebAssembly linear memory (a flat byte array).
MoonBit compiles its own memory allocator and reference-counting runtime into your `.wasm` file.
Because the `.wasm` binary manages its own memory, it does not need a host garbage collector.
This makes `wasm` portable across standalone runtimes such as Wasmtime, Wasmer, and WASI hosts.

Carrying that runtime increases binary size and JavaScript interop cost.
In the `wasm_strings` walkthrough, the linear `wasm` binary is 16,176 bytes versus 8,505 bytes for `wasm-gc`.

## How `wasm-gc` Works

The `wasm-gc` target compiles MoonBit structs, tuples, and arrays directly to WebAssembly GC types.
The host engine (V8, SpiderMonkey, or JavaScriptCore) tracks and collects those objects.
MoonBit does not bundle a separate allocator into your `.wasm` binary.

Fewer runtime helpers produce smaller binaries and faster startup in JavaScript hosts.
For numeric code in [Compile to WebAssembly (WasmGC)](./wasm-quickstart.md), the release binary is 275 bytes.
WasmGC runs in Node.js 22+, Deno, Cloudflare Workers, Chrome 119+, Firefox 120+, and Safari 18.2+.

## Direct JS String Passing Without Re-Encoding

Passing strings across the JavaScript and WebAssembly boundary is usually slow and verbose.

With **linear `wasm`**, your JavaScript caller must do five steps for each string:

1. Allocate space inside Wasm linear memory.
2. Encode the JS string into UTF-8 or UTF-16 bytes with `TextEncoder`.
3. Pass the `(ptr, len)` integer pair to the exported Wasm function.
4. Read the returned `(ptr, len)` bytes and decode them with `TextDecoder`.
5. Free both temporary buffers in linear memory.

With **`wasm-gc` and WebAssembly JS String Builtins**, you skip all five steps.
MoonBit maps its `String` type directly onto JavaScript strings through host builtins.
You enable this with one option in `moon.pkg`:

```moonbit
options(link: { "wasm-gc": { "use-js-builtin-string": true } })
```

At load time, JavaScript passes two options to `WebAssembly.instantiate`:

```javascript
{ builtins: ["js-string"], importedStringConstants: "_" }
```

- `builtins: ["js-string"]` supplies the `wasm:js-string` host operations (`length`, `charCodeAt`, `equals`, and `fromCharCodeArray`).
- `importedStringConstants: "_"` matches the `"_"` namespace `moonc` emits for string literals and loads them as JS strings.

With both options enabled, the `.wasm` binary needs no linear memory and no custom JavaScript imports.

## Walkthrough: Direct Strings in `wasm-gc`

Build and run a complete module named `wasm_strings`.

### Prerequisites

- Install the MoonBit toolchain (`moon`, `moonc`, and `moonrun`).
- Install Node.js 22 or newer (or a runtime that supports WasmGC and JS String Builtins).

### Step 1: Create the Module

Create a module named `wasm_strings` and enter its directory:

```bash
moon new wasm_strings && cd wasm_strings
```

```{note}
As in the [5-Minute Quickstart](./quickstart.md), this guide assumes the minimal flat `moon new` layout (`.gitignore`, `AGENTS.md`, `moon.mod`, `moon.pkg`, and `main.mbt`).
```

Because this package is a `foreign_library` that exports functions instead of running `fn main`, remove `main.mbt`:

```bash
rm main.mbt
```

### Step 2: Configure `moon.mod` and `moon.pkg`

Replace `moon.mod` to set `preferred_target = "wasm-gc"`:

```{literalinclude} /sources/wasm-strings/moon.mod
:language: moonbit
:caption: moon.mod
```

Replace `moon.pkg` to emit a linked `.wasm` binary (`foreign_library`) and enable JS string builtins:

```{literalinclude} /sources/wasm-strings/moon.pkg
:language: moonbit
:caption: moon.pkg
```

### Step 3: Write Exported String Functions

Create `wasm_strings.mbt` with two functions that accept and return `String`:

```{literalinclude} /sources/wasm-strings/wasm_strings.mbt
:language: moonbit
:caption: wasm_strings.mbt
```

Each function uses `to_owned()` to convert a trimmed `StringView` back into a `String`.
The `#export_name("...")` attribute exposes each function under that exact name to JavaScript.

### Step 4: Test the MoonBit Package

Create `wasm_strings_test.mbt` with a black-box test covering Unicode text, whitespace, and tag normalization:

```{literalinclude} /sources/wasm-strings/wasm_strings_test.mbt
:language: moonbit
:caption: wasm_strings_test.mbt
```

Run checks and tests on the `wasm-gc` target:

```bash
moon check --deny-warn --target wasm-gc
moon test --deny-warn --target wasm-gc
```

### Step 5: Build the Release `.wasm` Binary

Compile the package in release mode for `wasm-gc`:

```bash
moon build --target wasm-gc --release
```

MoonBit writes the binary to:

```text
_build/wasm-gc/release/build/wasm_strings.wasm
```

With `moonc v1.0.0-rc2`, this binary is 8,505 bytes.
The same package compiled with `--target wasm --release` is 16,176 bytes.

### Step 6: Call the Exports from JavaScript

Create `run.mjs` in the module root to load the `.wasm` binary with JS string builtins and call both exports:

```{literalinclude} /sources/wasm-strings/run.mjs
:language: javascript
:caption: run.mjs
```

`run.mjs` uses no `TextEncoder`, `TextDecoder`, or linear memory buffers.
Run the script with Node.js:

```bash
node run.mjs
```

Expected output:

```text
Hello, MoonBit 🚀!
Hello, stranger!
wasm-gc-strings
```

The emoji surrogate pair in `"  MoonBit 🚀  "` crosses the boundary intact.

Your finished module layout looks like this:

```text
wasm_strings
├── .gitignore
├── AGENTS.md
├── moon.mod
├── moon.pkg
├── run.mjs
├── wasm_strings.mbt
└── wasm_strings_test.mbt
```

## When to Pick Which Target

- **Pick `wasm-gc`** when you deploy to browsers, Node.js 22+, Deno, or Cloudflare Workers.
- **Enable `"use-js-builtin-string": true`** when your `wasm-gc` exports accept or return JS strings.
- **Pick `wasm`** when you target Wasmtime, Wasmer, WASI, embedded engines, or older runtimes without WasmGC.
- **Pick `js`** when you want zero Wasm instantiation overhead and tight integration with npm packages.

## Next Steps

- Share one package between a `js` browser app and a `native` backend in [Fullstack in One Module](./fullstack-one-project.md).
- Read the [FFI and Wasm Exports Reference](https://docs.moonbitlang.com/en/latest/language/ffi.html).
- Read the [Package Link Options Reference](https://docs.moonbitlang.com/en/latest/toolchain/moon/package.html#link-options).
