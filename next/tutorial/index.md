# Tutorials

Read the Getting Started tutorials in order, then pick a target guide or language cheatsheet.

## Getting Started

- [5-Minute Quickstart](./quickstart.md): Install MoonBit, create a module, and run the core commands.
- [Modules, Packages, and Imports](./create-module.md): Learn `moon.mod`, `moon.pkg`, package imports, visibility, and tests.
- [Working with Coding Agents](./using-agents.md): Use `AGENTS.md`, `moon ide`, `moon explain`, and `.mbti` files with coding agents.

## Target Guides

- [Native CLI Quickstart](./cli-quickstart.md): Build a native CLI with argument parsing and async HTTP.
- [Build an HTTP Server](./http-server.md): Serve a native JSON API with zero external dependencies.
- [Compile to WebAssembly (WasmGC)](./wasm-quickstart.md): Export MoonBit functions to `.wasm` and call them from JavaScript.
- [WebAssembly Linear vs. WasmGC](./wasm-vs-wasm-gc.md): Compare `wasm` and `wasm-gc`, and pass JavaScript strings without linear-memory buffers.
- [Fullstack in One Module](./fullstack-one-project.md): Share one validation package between a `js` frontend and a `native` backend.

## Coming From Another Language

- [MoonBit for TypeScript Developers](./for-typescript-programmers.md): Map TypeScript syntax, unions, nullability, and packages to MoonBit.
- [MoonBit for Rust Developers](./for-rust-programmers.md): Map Rust ownership, visibility, traits, and errors to MoonBit.
- [MoonBit for Go Developers](./for-go-programmers.md): Map Go modules, interfaces, error handling, and tests to MoonBit.

```{toctree}
:hidden:
quickstart
create-module
using-agents
cli-quickstart
http-server
wasm-quickstart
wasm-vs-wasm-gc
fullstack-one-project
for-typescript-programmers
for-rust-programmers
for-go-programmers
```
