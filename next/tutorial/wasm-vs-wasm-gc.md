# WebAssembly Linear vs. WasmGC

MoonBit compiles to two WebAssembly targets: `wasm` (linear memory) and `wasm-gc` (garbage-collected host types).
The main practical differences are binary size, runtime support, and JavaScript interop.
In particular, WasmGC passes strings across the boundary without copying through linear memory.

## Side-by-Side Comparison

| Feature | `wasm` (Linear Memory) | `wasm-gc` (Host GC) |
| --- | --- | --- |
| Memory and GC model | MoonBit compiles its own heap and allocator into linear memory | Host engine manages MoonBit structs and arrays as WebAssembly GC types |
| Binary size | Larger (bundles MoonBit's allocator and runtime) | Smaller (reuses host GC) |
| Runtime support | Wasmtime, Wasmer, WASI, and Node.js | Current browsers, Node.js 22+, and Cloudflare Workers |
| JS string interop | Encode and decode through linear memory | Direct JS string passing via `use-js-builtin-string` |
| Best use cases | Standalone WASI binaries and non-JS runtimes | Browser apps, edge workers, and JS host libraries |

## How Linear `wasm` Works

The `wasm` target uses standard WebAssembly linear memory (a flat byte array).
MoonBit compiles its own memory allocator and reference-counting runtime into your `.wasm` file.
Because the `.wasm` binary manages its own memory, it does not need a host garbage collector.
This makes `wasm` portable across standalone runtimes such as Wasmtime, Wasmer, and WASI hosts.

Carrying that runtime increases binary size and JavaScript interop cost.
WebAssembly linear memory can only grow and never shrinks back to the host runtime until the instance exits.

## How `wasm-gc` Works

The `wasm-gc` target compiles MoonBit structs, tuples, and arrays directly to WebAssembly GC types.
The host engine (V8, SpiderMonkey, or JavaScriptCore) tracks, collects, and reclaims those objects automatically.
MoonBit does not bundle a separate allocator into your `.wasm` binary.

Fewer runtime helpers produce smaller binaries and faster startup in JavaScript hosts.
For pure numeric code in [Compile to WebAssembly (WasmGC)](./compile-to-wasm.md), the gap is small: 275 bytes versus 323 bytes for linear `wasm`.
Once a module allocates strings or structs, `wasm-gc` binaries are roughly half the size.
WasmGC runs in current browsers, Node.js 22+, and Cloudflare Workers.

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

### Example: Passing Strings Directly

Using the same `foreign_library` setup from [Compile to WebAssembly (WasmGC)](./compile-to-wasm.md), add `"use-js-builtin-string": true` to `moon.pkg`:

```{literalinclude} /sources/wasm-strings/moon.pkg
:language: moonbit
:caption: moon.pkg
```

Export functions that accept and return `String` with `#export_name("...")`:

```{literalinclude} /sources/wasm-strings/wasm_strings.mbt
:language: moonbit
:caption: wasm_strings.mbt
```

Load the compiled module with `{ builtins: ["js-string"], importedStringConstants: "_" }` and call both exports directly with no `TextEncoder`, `TextDecoder`, or linear memory buffers:

```{literalinclude} /sources/wasm-strings/run.mjs
:language: javascript
:caption: run.mjs
```

Build and run with Node.js 22 or newer:

```bash
moon build --target wasm-gc --release
node run.mjs
```

Expected output:

```text
Hello, MoonBit 🚀!
Hello, stranger!
wasm-gc-strings
```

With `moonc v1.0.0-rc2`, this binary is 8,505 bytes with `--target wasm-gc --release`, versus 16,176 bytes with `--target wasm --release`.

## When to Pick Which Target

- **Pick `wasm-gc`** when you deploy to browsers, Node.js 22+, or Cloudflare Workers.
- **Enable `"use-js-builtin-string": true`** when your `wasm-gc` exports accept or return JS strings.
- **Pick `wasm`** when you target Wasmtime, Wasmer, WASI, embedded engines, or older runtimes without WasmGC.
- **Pick `js`** when you want zero Wasm instantiation overhead and tight integration with npm packages.

## Next Steps

- Compare MoonBit with your background in [MoonBit for TypeScript Developers](./for-typescript-programmers.md), [MoonBit for Rust Developers](./for-rust-programmers.md), or [MoonBit for Go Developers](./for-go-programmers.md).
- Read the [FFI and Wasm Exports Reference](https://docs.moonbitlang.com/en/latest/language/ffi.html).
- Read the [Package Link Options Reference](https://docs.moonbitlang.com/en/latest/toolchain/moon/package.html#link-options).
