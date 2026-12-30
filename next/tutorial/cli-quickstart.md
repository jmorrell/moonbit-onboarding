# Build a CLI

Build a native MoonBit command-line tool that downloads a URL to standard output or a file.
This guide splits the CLI into two packages:

- Put argument parsing and download logic in the `app/` library subpackage.
- Keep the root executable (`main.mbt`) thin so it reads arguments and calls `@app`.
- Use `moonbitlang/core/async` for native IO.
- Test argument parsing without network access.

## Prerequisites

- Install the MoonBit toolchain (`moon`, `moonc`, and `moonrun`).
- Install a C compiler (such as `clang` or `gcc`) for the `native` target.

## Step 1: Create the Module and Configure `moon.mod`

Create a new module named `download_cli` and enter its directory:

```bash
moon new download_cli && cd download_cli
```

```{note}
As in the [5-Minute Quickstart](./quickstart.md), this guide assumes the minimal flat `moon new` layout (`.gitignore`, `AGENTS.md`, `moon.mod`, `moon.pkg`, and `main.mbt`).
```

Replace `moon.mod` to set `preferred_target = "native"`.
With this setting, `moon run`, `moon build`, and `moon test` default to the `native` target:

```{literalinclude} /sources/cli-quickstart/moon.mod
:language: moonbit
:caption: moon.mod
```

## Step 2: Create the `app/` Library Package

Create the `app` directory for your argument parser and download logic:

```bash
mkdir app
```

Create `app/moon.pkg` to import argument parsing, async IO, and test helpers:

```{literalinclude} /sources/cli-quickstart/app/moon.pkg
:language: moonbit
:caption: app/moon.pkg
```

Both `moonbitlang/core/argparse` and `moonbitlang/core/async` ship in the standard library, so you do not need `moon add`.
The `for "test"` block imports `moonbitlang/core/test` only when you run tests.

`moonbitlang/core/async` provides native async IO and is marked experimental.
Add `options("allow-experimental-packages": true)` to opt in and silence experimental-package warnings.

## Step 3: Add Argument Parsing

The `app` package defines the CLI interface and parses arguments into a typed `Config` struct.
The `command()` function sets the displayed program name to `moon-fetch`.

Create `app/config.mbt`:

```{literalinclude} /sources/cli-quickstart/app/config.mbt
:language: moonbit
:caption: app/config.mbt
```

Key syntax in `app/config.mbt`:

- `-> Config raise` lets `parse_config` raise errors via `fail(...)`, and `argv~` passes `argv` to the labeled `argv` parameter.
- `guard ... is ... else` matches the parsed map and raises an error early if `"url"` is missing.

## Step 4: Put Async IO Behind One Function

Create `app/download.mbt` to download the URL to a file (`-o`) or standard output:

```{literalinclude} /sources/cli-quickstart/app/download.mbt
:language: moonbit
:caption: app/download.mbt
```

Key details in `app/download.mbt`:

- `pub async fn` marks a function that performs async IO.
  Unlike JavaScript or Rust, MoonBit has no `await` keyword: calling an `async` function inside another `async fn` suspends automatically.
  Async functions can also raise errors (such as `fail(...)`) without writing `raise` in their signature.
- `app/download.mbt` uses `Config` from `app/config.mbt` with no import because both files belong to the `app` package.
- `defer` closes each stream when `run` returns, and `200..<300` matches HTTP 2xx status codes.

## Step 5: Test the Pure Logic

Argument parsing does no IO, so black-box tests need no network access.
In `app/cli_test.mbt`, MoonBit imports the `app` package automatically as `@app`.

Create `app/cli_test.mbt`:

```{literalinclude} /sources/cli-quickstart/app/cli_test.mbt
:language: moonbit
:caption: app/cli_test.mbt
```

Run checks and tests from the module root:

```bash
moon check --deny-warn
moon test --deny-warn
```

## Step 6: Wire Up the Root Executable

The root package builds the executable binary.
Keep `pkgtype(kind: "executable")`, import `"username/download_cli/app"` (automatically bound to `@app`), and enable experimental packages for `async fn main`.
If your `moon.mod` uses a different `name`, substitute it in the import path.

Replace `moon.pkg`:

```{literalinclude} /sources/cli-quickstart/moon.pkg
:language: moonbit
:caption: moon.pkg
```

Keep `main.mbt` minimal: read command-line arguments, parse the config, and call `@app.run`.

Replace `main.mbt`:

```{literalinclude} /sources/cli-quickstart/main.mbt
:language: moonbit
:caption: main.mbt
```

Declaring `async fn main` starts the async runtime automatically, and `argv[1:]` skips the program path at index 0.

## Step 7: Run and Build the CLI

Run checks and tests from the module root:

```bash
moon check --deny-warn
moon test --deny-warn
```

Place `--` before CLI flags so `moon run .` forwards them to your program.

Write a response body to standard output:

```bash
moon run . -- https://www.moonbitlang.com/llms.txt | head -n 20
```

Write a response body to a file:

```bash
moon run . -- https://www.moonbitlang.com/llms.txt -o llms.txt
```

Print the CLI help text:

```bash
moon run . -- --help
```

Build a native binary:

```bash
moon build --target native
```

MoonBit writes the executable to `_build/native/debug/build/download_cli.exe` (even on macOS and Linux).

Run the compiled binary directly:

```bash
./_build/native/debug/build/download_cli.exe https://www.moonbitlang.com/llms.txt -o llms.txt
```

Your finished module layout looks like this:

```text
download_cli
├── .gitignore
├── AGENTS.md
├── app
│   ├── cli_test.mbt
│   ├── config.mbt
│   ├── download.mbt
│   └── moon.pkg
├── main.mbt
├── moon.mod
└── moon.pkg
```

## Next Steps

- Serve a native JSON API in [Build an HTTP Server](./http-server.md).
- Read the [Moon CLI Commands Reference](https://docs.moonbitlang.com/en/latest/toolchain/moon/commands.html) and [Async Reference](https://docs.moonbitlang.com/en/latest/language/async-experimental.html).
