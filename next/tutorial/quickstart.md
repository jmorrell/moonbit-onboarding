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

## Create a Module

Create a new module named `hello` and enter its directory:

```bash
moon new hello
cd hello
```

`moon new hello` generates this layout:

```text
hello
├── .gitignore
├── AGENTS.md
├── moon.mod
├── moon.pkg
└── main.mbt
```

```{note}
This prototype assumes a minimal `moon new` template.
Today's `moon new` also creates a root library package, `cmd/main/`, test files, and Git or CI files.
```

## What `moon new` Generates

### `AGENTS.md` (Agent Guide)

`AGENTS.md` gives AI coding agents MoonBit conventions, `///|` block-style rules, and verification commands (`moon check`, `moon test`, `moon fmt`, `moon info`).
See [Working with Coding Agents](./using-agents.md) for details.

### `moon.mod` (Module Manifest)

```{literalinclude} /sources/quickstart/moon.mod
:language: moonbit
:caption: moon.mod
```

`moon.mod` plays the same role as `package.json`, `go.mod`, or `Cargo.toml`.
Each project has one `moon.mod` file at the repository root.
It sets the module name (`username/hello`), version, and external dependencies.
This starter project has no external dependencies yet.

### `moon.pkg` (Package Manifest)

```{literalinclude} /sources/quickstart/moon.pkg
:language: moonbit
:caption: moon.pkg
```

Unlike TypeScript, Rust, Python, or Go, MoonBit `.mbt` files do not have `import` lines at the top.
Instead, each directory defines its shared imports in one `moon.pkg` file.

`moon.pkg` has two roles:

1. It marks the directory as a MoonBit package.
   All `.mbt` files in that folder compile together as one namespace.
2. It configures the package and lists its folder-wide imports.
   Here, `pkgtype(kind: "executable")` tells `moon` to build a runnable program instead of a library.

Having both `moon.mod` and `moon.pkg` can feel redundant in a one-file project.
The split helps when a project grows into multiple packages; see [Modules, Packages, and Imports](./create-module.md).

### `main.mbt` (Source File)

```{literalinclude} /sources/quickstart/main.mbt
:language: moonbit
:caption: main.mbt
```

Now we get to actual MoonBit code!

`main.mbt` contains `fn main`, the entry point for your program.
The filename `main.mbt` is a convention, not a special name.
`pkgtype(kind: "executable")` looks for `fn main` in any `.mbt` file in the directory.
All `.mbt` files in the same directory share one namespace.

## Top-Level Block Separators (`///|`)

You might have noticed the funny little `///|` comment at the top of `main.mbt`.
This is MoonBit's **top-level block separator**.
It splits top-level declarations so the compiler, IDE, and coding agents can parse and edit blocks independently.
You do not need to type it by hand; `moon fmt` inserts `///|` automatically before each top-level declaration.

Two rules determine where this separator belongs:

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

This separator may look unusual and unnecessary at first, especially because `moon fmt` adds it for you.
It helps MoonBit give clearer errors on incomplete, mid-edit code, and it keeps compilation lightning fast as projects grow large.

## Run, Test, and Format

Run these four commands from the `hello` module root.

Run the package in the current directory (`.`):

```bash
moon run .
```

Expected output:

```text
Hello, MoonBit!
```

Type-check the module without running or building binaries:

```bash
moon check
```

Format all `.mbt`, `moon.mod`, and `moon.pkg` files and insert `///|` block separators:

```bash
moon fmt
```

Run all tests in the module:

```bash
moon test
```

This starter project has no tests yet, so `moon test` reports 0 tests.
Let's add one.

Replace `main.mbt` to extract a `greeting` function and add an inline `test` block:

```{code-block} moonbit
:caption: main.mbt
:class: top-level
///|
fn greeting(name : String) -> String {
  "Hello, \{name}!"
}

///|
fn main {
  println(greeting("MoonBit"))
}

///|
test "greeting" {
  assert_eq(greeting("MoonBit"), "Hello, MoonBit!")
}
```

`\{name}` embeds a value inside a string literal.
`test` blocks and `assert_eq` are built into MoonBit, so you need no test framework.

Run `moon test` again:

```bash
moon test
```

Expected output:

```text
Total tests: 1, passed: 1, failed: 0.
```

As your project grows, see [Modules, Packages, and Imports](./create-module.md) to move tests into separate `*_wbtest.mbt` and `*_test.mbt` files.

## Next Steps

- Continue to [Modules, Packages, and Imports](./create-module.md) to build a multi-package module with tests and error handling.
- Read the [MoonBit Language Reference](https://docs.moonbitlang.com/en/latest/language/index.html) or try the [Interactive Language Tour](https://tour.moonbitlang.com).
