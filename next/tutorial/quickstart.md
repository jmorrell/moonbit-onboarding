# 5-Minute Quickstart

Install MoonBit, create a module, inspect every generated file, and run the core toolchain commands.

## Install MoonBit

On Linux or macOS, run:

```bash
curl -fsSL https://cli.moonbitlang.com/install/unix.sh | bash
```

On Windows PowerShell, run:

```powershell
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser; irm https://cli.moonbitlang.com/install/powershell.ps1 | iex
```

The installer updates your `PATH` and installs three commands in `$HOME/.moon/bin`:

- `moon`: The main CLI. It creates projects, manages dependencies, formats code, and runs builds and tests.
- `moonc`: The MoonBit compiler. It compiles `.mbt` files to Wasm, WasmGC, JavaScript, or native binaries.
- `moonrun`: The local WebAssembly runtime. It runs compiled `.wasm` programs and tests from your terminal without a browser.

You run `moon` directly; it invokes `moonc` and `moonrun` automatically when needed.

Verify all three commands and print their versions:

```bash
moon version --all
```

Example output:

```text
moon 0.1.20261207 (454d7df 2026-12-07) ~/.moon/bin/moon
moonc v1.0.0-rc2+ca74ebe6d (2026-12-04) ~/.moon/bin/moonc
moonrun 0.1.20261207 (454d7df 2026-12-07) ~/.moon/bin/moonrun
```

Each line prints the version, build date, and installed path for one command.

If your terminal cannot find `moon`, restart your terminal and run the command again.

Update the toolchain later with:

```bash
moon upgrade
```

## Create Your First Module

Create a new module named `hello` and enter its directory:

```bash
moon new hello
cd hello
```

`moon new hello` generates this layout:

```text
hello
├── .githooks
│   ├── README.md
│   └── pre-commit
├── .github
│   └── workflows
│       └── stable_check.yml
├── .gitignore
├── AGENTS.md
├── LICENSE
├── README.mbt.md
├── README.md
├── cmd
│   └── main
│       ├── main.mbt
│       └── moon.pkg
├── hello.mbt
├── hello_test.mbt
├── hello_wbtest.mbt
├── moon.mod
└── moon.pkg
```

## Understand Every Generated File

| Path | Role |
| --- | --- |
| `moon.mod` | Module manifest: module name (`username/hello`), version, dependencies, and default target. |
| `moon.pkg` | Root package manifest: package imports and options for the root library package. |
| `cmd/main/moon.pkg` | Executable package manifest with `pkgtype(kind: "executable")`. |
| `cmd/main/main.mbt` | Program entry point containing `fn main`. |
| `hello.mbt` | Starter source file for root library code. |
| `hello_wbtest.mbt` | White-box test file with access to private items in the root package. |
| `hello_test.mbt` | Black-box test file that tests the public API through the `@hello` package alias. |
| `README.mbt.md` / `README.md` | Module README; `.mbt.md` files can contain checked MoonBit code blocks. |
| `AGENTS.md` | Guidance for AI coding agents working in this module. |
| `LICENSE` | Default license file (`Apache-2.0`). |

The hidden `.githooks/` and `.github/` directories and `.gitignore` configure Git hooks, ignores, and CI checks.

## Modules and Packages

`moon.mod` marks the **module** root and declares external module dependencies.
Every directory with a `moon.pkg` file is one **package**, and its `.mbt` files share one flat namespace.
You declare package imports once in `moon.pkg`, so `.mbt` files have no top-of-file `import` lines.

## Top-Level Block Separators (`///|`)

Open `cmd/main/main.mbt`:

```{code-block} moonbit
:caption: cmd/main/main.mbt
:class: top-level
///|
/// Entry point for the CLI or runnable program in this template.
/// Keep main focused; move logic into the library package.
/// Run with `moon run cmd/main` from the project root.
fn main {
  println("Hello")
}
```

`///|` is MoonBit's **top-level block separator**.
It lets the compiler and IDE parse each top-level declaration independently.
`moon fmt` inserts `///|` automatically before each top-level `fn`, `let`, `struct`, `enum`, `suberror`, `trait`, `impl`, or `test` block.

Follow two rules when you write `///|`:

- Never place `///|` inside a function body or nested block.
- Never place `///|` between a `///` doc comment or `#derive(...)` attribute and its declaration.

Put `///|` above the doc comments and attributes for that declaration:

```{code-block} moonbit
:caption: Example top-level block
:class: top-level
///|
/// Adds two 32-bit integers.
pub fn add(a : Int32, b : Int32) -> Int32 {
  a + b
}
```

## Run the Core Commands

Run these four commands from the `hello` module root.

Execute the program in `cmd/main`:

```bash
moon run cmd/main
```

Expected output:

```text
Hello
```

Run all tests in the module:

```bash
moon test
```

The starter template has no test blocks yet, so `moon test` reports 0 tests until you add one.

Format all `.mbt`, `moon.mod`, and `moon.pkg` files:

```bash
moon fmt
```

Type-check the module without building binaries:

```bash
moon check
```

## Next Steps

- Continue to [Modules, Packages, and Imports](./create-module.md) to build a multi-package module with tests and error handling.
- Read the [MoonBit Language Reference](https://docs.moonbitlang.com/en/latest/language/index.html) or try the [Interactive Language Tour](https://tour.moonbitlang.com).
