# MoonBit Onboarding

MoonBit compiles one codebase to `wasm`, `wasm-gc`, `js`, and `native` targets.
This site is an onboarding documentation prototype for [`moonbitlang/moonbit-docs`](https://github.com/moonbitlang/moonbit-docs).

## Getting Started

Read these three tutorials in order if you have never written MoonBit before.

- [5-Minute Quickstart](./tutorial/quickstart.md): Install MoonBit, create a module, and run the core toolchain commands.
- [Modules, Packages, and Imports](./tutorial/create-module.md): Learn `moon.mod`, `moon.pkg`, package imports, visibility, and tests.
- [Working with Coding Agents](./tutorial/using-agents.md): Use `AGENTS.md`, `moon ide`, `moon explain`, and `.mbti` files with coding agents.

## Target Guides

Build runnable outputs for native binaries, HTTP servers, WebAssembly, and fullstack apps.

- [Native CLI Quickstart](./tutorial/cli-quickstart.md): Build a native command-line tool with argument parsing and async HTTP.
- [Build an HTTP Server](./tutorial/http-server.md): Serve a native JSON API with zero external dependencies.
- [Compile to WebAssembly (WasmGC)](./tutorial/wasm-quickstart.md): Export MoonBit functions to `.wasm` and call them from JavaScript.
- [WebAssembly Linear vs. WasmGC](./tutorial/wasm-vs-wasm-gc.md): Compare `wasm` and `wasm-gc`, and pass JavaScript strings without linear-memory buffers.
- [Fullstack in One Module](./tutorial/fullstack-one-project.md): Share one validation package between a `js` frontend and a `native` backend.

## Coming From Another Language

Compare MoonBit syntax and project layout with your current language.

- [MoonBit for TypeScript Developers](./tutorial/for-typescript-programmers.md)
- [MoonBit for Rust Developers](./tutorial/for-rust-programmers.md)
- [MoonBit for Go Developers](./tutorial/for-go-programmers.md)

## Official Resources

- [Interactive Language Tour](https://tour.moonbitlang.com): Try MoonBit syntax in your browser.
- [Language Reference](https://docs.moonbitlang.com/en/latest/language/index.html): Complete MoonBit language specification.
- [Toolchain Reference](https://docs.moonbitlang.com/en/latest/toolchain/index.html): Full `moon` CLI, `moon.mod`, and `moon.pkg` reference.
- [mooncakes.io](https://mooncakes.io): Package registry and [standard library API docs](https://mooncakes.io/docs/moonbitlang/core/).

```{toctree}
:hidden:
tutorial/index
```
