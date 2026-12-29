# Native CLI Quickstart

Build a native MoonBit command-line tool that downloads a URL to standard output or a file.
This guide uses the standard MoonBit layout for CLI projects:

- Put argument parsing and core logic in the root library package.
- Keep `cmd/main` small and focused on entry-point wiring.
- Use `moonbitlang/core/async` for native IO.
- Test argument parsing without network access.

## Step 1: Create the Module

Create a new module named `download_cli` and enter its directory:

```bash
moon new download_cli
cd download_cli
```

Delete the three starter source files that this guide replaces:

```bash
rm download_cli.mbt download_cli_test.mbt download_cli_wbtest.mbt
```

Keep the repository files (`.gitignore`, `.githooks/`, `.github/`, `AGENTS.md`, `LICENSE`, `README.mbt.md`).
After all steps, your source layout matches this tree:

```text
download_cli
├── cmd
│   └── main
│       ├── main.mbt
│       └── moon.pkg
├── cli_test.mbt
├── config.mbt
├── download.mbt
├── moon.mod
└── moon.pkg
```

## Step 2: Configure the Module Manifest

Replace `moon.mod` to set `preferred_target = "native"`.
With this setting, `moon run`, `moon build`, and `moon test` default to the `native` target:

```{literalinclude} /sources/cli-quickstart/moon.mod
:language: moonbit
:caption: moon.mod
```

## Step 3: Configure the Root Package Manifest

Replace `moon.pkg` to import argument parsing, async IO, and test helpers:

```{literalinclude} /sources/cli-quickstart/moon.pkg
:language: moonbit
:caption: moon.pkg
```

Both `moonbitlang/core/argparse` and `moonbitlang/core/async` ship in the standard library.
You do not need `moon add` to use them.
The `for "test"` block imports `moonbitlang/core/test` only when you run tests.

`moonbitlang/core/async` targets `native` best, and its API is still experimental before 1.0 stability.
Add `options("allow-experimental-packages": true)` to opt in and silence experimental-package warnings.

## Step 4: Keep Parsing in the Library Package

The root package defines the CLI interface and parses arguments into a typed `Config` struct.
The `command()` function sets the displayed program name to `moon-fetch`.

Create `config.mbt`:

```{literalinclude} /sources/cli-quickstart/config.mbt
:language: moonbit
:caption: config.mbt
```

## Step 5: Put Async IO Behind One Function

The `run` function downloads the URL.
If the user passes `-o`, it writes the response body to a file.
Otherwise, it writes the body to standard output.

Create `download.mbt`:

```{literalinclude} /sources/cli-quickstart/download.mbt
:language: moonbit
:caption: download.mbt
```

## Step 6: Keep `cmd/main` Thin

The `cmd/main` package builds the executable binary.
Its `moon.pkg` declares `pkgtype(kind: "executable")` and imports `username/download_cli` as `@app`.

Replace `cmd/main/moon.pkg`:

```{literalinclude} /sources/cli-quickstart/cmd/main/moon.pkg
:language: moonbit
:caption: cmd/main/moon.pkg
```

Keep `cmd/main/main.mbt` minimal: read command-line arguments, parse the config, and call `@app.run`.

Replace `cmd/main/main.mbt`:

```{literalinclude} /sources/cli-quickstart/cmd/main/main.mbt
:language: moonbit
:caption: cmd/main/main.mbt
```

## Step 7: Test the Pure Logic

Argument parsing does no IO, so black-box tests need no network access.
In `*_test.mbt` files, MoonBit imports the root package automatically as `@download_cli`.

Create `cli_test.mbt`:

```{literalinclude} /sources/cli-quickstart/cli_test.mbt
:language: moonbit
:caption: cli_test.mbt
```

Run checks and tests from the module root:

```bash
moon check --deny-warn
moon test --deny-warn
```

## Step 8: Run and Build the CLI

Place `--` before CLI flags so `moon run` forwards them to your program.

Write a response body to standard output:

```bash
moon run cmd/main -- https://example.com/feed.xml
```

Write a response body to a file:

```bash
moon run cmd/main -- https://example.com/feed.xml -o feed.xml
```

Print the CLI help text:

```bash
moon run cmd/main -- --help
```

Build a native binary:

```bash
moon build --target native
```

MoonBit writes the executable to `_build/native/debug/build/cmd/main/main.exe`.

## Next Steps

- Share one library package across `js` and `native` targets in [Fullstack in One Module](./fullstack-one-project.md).
- Read the [Moon CLI Commands Reference](https://docs.moonbitlang.com/en/latest/toolchain/moon/commands.html) and [Async Reference](https://docs.moonbitlang.com/en/latest/language/async-experimental.html).
