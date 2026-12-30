# Modules, Packages, and Imports

Build a multi-package MoonBit module using only the standard library.
You will split code into packages, configure imports and visibility, handle typed errors, and move tests into separate files.

## Step 1: Create the Module and Inspect `moon.mod`

Create a new module named `greeter` and enter its directory:

```bash
moon new greeter && cd greeter
```

```{note}
As in the [5-Minute Quickstart](./quickstart.md), this guide assumes the minimal flat `moon new` layout (`.gitignore`, `AGENTS.md`, `moon.mod`, `moon.pkg`, and `main.mbt`).
```

The generated `moon.mod` should look something like this:

```{literalinclude} /sources/create-module/moon.mod
:language: moonbit
:caption: moon.mod (minimal example)
```

`moon.mod` marks the **module** root and sets module-wide fields:

- `name`: your module identifier in `<owner>/<project>` form (for example, `alice/greeter` if you ran `moon login`, or `username/greeter` by default).
  Every package import path inside this module starts with this name.
- `version`: the semantic version string.

In larger projects, you may also see fields that are omitted from this minimal example:

- `readme`: path to the module README file.
- `license`: the SPDX license identifier (for example, `"Apache-2.0"`).
- `preferred_target`: the default build target (`"wasm"`, `"wasm-gc"`, `"js"`, or `"native"`).
- `import`: external module dependencies added with `moon add`.

A fuller `moon.mod` looks like this:

```{code-block} moonbit
:caption: moon.mod (fuller example)
name = "alice/greeter"

version = "0.1.0"

readme = "README.md"

license = "Apache-2.0"

preferred_target = "wasm-gc"

import {
  "moonbitlang/x@0.4.6",
}
```

### How Packages and `moon.pkg` Fit Together

Every MoonBit module has one `moon.mod` at its root (usually the root of your repository).
It configures the entire module, including external module dependencies.

A real MoonBit app has many `moon.pkg` files.
Each package directory has its own `moon.pkg` file for that directory's imports and options.
You can think of `moon.pkg` as replacing the `import` statements at the top of every file in that folder.

Every package derives its import path from `name` in `moon.mod` plus its directory path.
For example, if `name` is `alice/greeter`:

- The root directory is `alice/greeter`.
- A `format/` subdirectory with a `moon.pkg` file is `alice/greeter/format`.

Wherever a `moon.pkg` file imports `username/greeter` below, substitute the exact `name` from your `moon.mod`.

## Step 2: Create a Subpackage (`format/`)

A directory becomes a MoonBit **package** when it contains a `moon.pkg` file.
Create the `format` directory and add an empty `moon.pkg` file:

```bash
mkdir format
touch format/moon.pkg
```

`format/moon.pkg` is completely empty, and that is normal.
Even when empty, `moon.pkg` marks `format/` as a MoonBit library package with no imports yet.
All `.mbt` files inside `format/` share one namespace without per-file `import` lines.
Packages are per-directory, not recursive: a subfolder like `format/helpers/` needs its own `moon.pkg` and becomes a separate package.
To split code within one package without adding imports, place sibling `.mbt` files in the same directory.

Create `format/format.mbt`:

```{literalinclude} /sources/create-module/format/format.mbt
:language: moonbit
:caption: format/format.mbt
```

Both `shout` and `badge` use `pub fn`, so other packages can call them.
Functions without `pub` stay private to the `format` package, and `\{tag}` interpolates variables into string literals.

## Step 3: Convert the Root Package to a Library and Import Packages

In the [5-Minute Quickstart](./quickstart.md), the root package was an executable (`main.mbt` and `pkgtype(kind: "executable")`).
Now we are building a reusable library plus a CLI.

Delete `main.mbt`:

```bash
rm main.mbt
```

Replace the root `moon.pkg` (using your module's `name` if it differs from `username/greeter`):

```{literalinclude} /sources/create-module/moon.pkg
:language: moonbit
:caption: moon.pkg
```

Removing `pkgtype(kind: "executable")` turns the root directory into a library package.
The `import` block declares `"username/greeter/format"` (`@fmt`) and `"moonbitlang/core/string"` for every `.mbt` file in the root directory.

These rules govern `moon.pkg` imports:

- **Default alias:** The last path segment becomes the `@alias`.
  Importing `"username/greeter/format"` exposes `@format.shout`, and `"moonbitlang/core/string"` exposes `@string`.
- **Custom alias:** Add `@name` after the path to override the default.
  `"username/greeter/format" @fmt` binds the package to `@fmt` instead of `@format`.
- **Test-only imports:** `for "test"` applies only to black-box tests (`*_test.mbt`), and `for "wbtest"` applies only to white-box tests (`*_wbtest.mbt`).
- **Builtins and prelude:** Builtins (`Int32`, `String`, `Bool`, `Unit`) need no import.
  Prelude items (`Array`, `Option`, `Result`, `println`, `inspect`, `assert_eq`) also need no import.
  Other `moonbitlang/core/*` packages require an entry in `moon.pkg`.

### Shortening Imported Names with `using`

Inside a `.mbt` file, you can bring imported symbols into local scope with `using`:

```moonbit
///|
using @fmt {shout}
```

You can then write `shout(...)` instead of `@fmt.shout(...)` in that file.
Add `pub` (`pub using @fmt {shout}`) to re-export the symbol from your package.

## Step 4: Visibility, Public API, and Typed Errors

MoonBit gives types four visibility levels.
Understanding `pub` versus `pub(all)` prevents the most common beginner compiler error.

| Modifier | Visibility outside the package |
| --- | --- |
| `priv` | Invisible outside the package. |
| *(none)* | **Abstract:** type name is visible, fields and constructors are hidden. |
| `pub` | **Read-only:** callers can read fields and match patterns, but cannot construct or mutate values. |
| `pub(all)` | **Fully public:** callers can read, construct, and mutate values freely. |

External packages cannot construct a `pub struct` directly.
Use `pub struct` when callers should construct values only through your helper functions.
Use `pub(all) struct` when callers should build struct literals directly.

MoonBit functions report recoverable failures with `suberror` and `raise`:

- Define a typed error with `pub(all) suberror GreetingError`.
- Annotate fallible functions with `-> ReturnType raise GreetingError`.
- Call `raise EmptyName` to abort and return the error.
- Handle errors at the call site with `try { ... } catch { ... }`.

Create `greeter.mbt`:

```{literalinclude} /sources/create-module/greeter.mbt
:language: moonbit
:caption: greeter.mbt
```

Key details in `greeter.mbt`:

- `clean_name` has no `pub` modifier, so only the root package can call it.
- `raw.trim()` returns a `StringView` slice, and `.to_owned()` converts it back into a `String`.
- `Greeting` uses `pub(all) struct`, so callers can construct `{ message: ..., repeat: ... }` directly.
- `Summary` uses `pub struct`, so callers read `summary.text` and `summary.count`, but call `build_summary` to construct one.
- `#derive(Eq, Debug)` generates equality and debug implementations.
- `pub extend` promotes `equal` and `not_equal` into dot-callable methods.
- Inside `greet_many`, `greet(name)` propagates `GreetingError` automatically because `greet_many` also declares `raise GreetingError`.

## Step 5: Move Tests Into Separate Files

At the end of the [5-Minute Quickstart](./quickstart.md), you put an inline `test` block inside `main.mbt`.
As a package grows, move tests into separate files named by suffix.
Test files can also use their own `for "test"` or `for "wbtest"` imports in `moon.pkg`.

### White-Box Tests (`*_wbtest.mbt`)

White-box tests run inside the package scope.
They can call private functions like `clean_name` directly without a `@greeter.` prefix.

Create `greeter_wbtest.mbt`:

```{literalinclude} /sources/create-module/greeter_wbtest.mbt
:language: moonbit
:caption: greeter_wbtest.mbt
```

### Black-Box Tests (`*_test.mbt`)

Black-box tests compile as an external caller of the package.
MoonBit imports the current package automatically as `@greeter`.
If you forget `pub` or `pub(all)` on an exported symbol, black-box tests catch the mistake immediately.

Create `greeter_test.mbt`:

```{literalinclude} /sources/create-module/greeter_test.mbt
:language: moonbit
:caption: greeter_test.mbt
```

`@test.assert_eq` comes from `moonbitlang/core/test` and works on types deriving `Eq` and `Debug`.
Builtin `assert_eq` requires `Show`.

### Snapshot Tests (`inspect`)

`inspect(value, content="...")` compares the formatted string of `value` against `content`.
You can omit `content` when writing a new test, then let MoonBit fill it in:

```bash
moon test --update
```

Review the updated `content` strings in `git diff` to verify the recorded behavior.

Run all tests with warnings treated as errors:

```bash
moon test --deny-warn
```

## Step 6: Add `cmd/main` and Inspect the Public API

Executable packages declare `pkgtype(kind: "executable")` in `moon.pkg` and import your library package by full path.

Create the `cmd/main` directory:

```bash
mkdir -p cmd/main
```

Create `cmd/main/moon.pkg` (using the exact `name` from your `moon.mod`):

```{literalinclude} /sources/create-module/cmd/main/moon.pkg
:language: moonbit
:caption: cmd/main/moon.pkg
```

Create `cmd/main/main.mbt`:

```{literalinclude} /sources/create-module/cmd/main/main.mbt
:language: moonbit
:caption: cmd/main/main.mbt
```

Run checks and execute `cmd/main` from the module root (`--deny-warn` treats warnings as errors):

```bash
moon check --deny-warn
moon run cmd/main
```

Expected output from `moon run cmd/main`:

```text
[GREET] HELLO, MOONBIT! (x2)
```

### Generate the Public API Summary (`moon info`)

Run `moon info` to generate a `pkg.generated.mbti` file for each package:

```bash
moon info
```

Each `pkg.generated.mbti` lists every public type, error, and function signature in that package.
Here is the generated file for the root package:

```{literalinclude} /sources/create-module/pkg.generated.mbti
:language: moonbit
:caption: pkg.generated.mbti
```

Check `pkg.generated.mbti` in pull requests to spot accidental API changes.

Your finished module layout looks like this:

```text
greeter
├── .gitignore
├── AGENTS.md
├── cmd
│   └── main
│       ├── main.mbt
│       └── moon.pkg
├── format
│   ├── format.mbt
│   └── moon.pkg
├── greeter.mbt
├── greeter_test.mbt
├── greeter_wbtest.mbt
├── moon.mod
└── moon.pkg
```

## Step 7: External Dependencies and `internal/` Packages

### Adding External Dependencies (Two-Step Rule)

Adding a third-party package from [mooncakes.io](https://mooncakes.io) always takes two steps:

1. Run `moon add owner/module` from the module root to add the dependency to `moon.mod`.
2. Add `"owner/module/subpkg"` to the `import` block in each `moon.pkg` that uses it.

Standard library packages under `moonbitlang/core/*` ship with the toolchain and skip step 1.

### Hiding Implementation Packages with `internal/`

Place private subpackages inside a directory named `internal/`.
Only `username/greeter` and its subpackages can import `username/greeter/internal/parser`.
External modules cannot import any package under `internal/`.

## Next Steps

- Continue to [Working with Coding Agents](./using-agents.md) to navigate code and verify edits with coding agents.
- Build a native CLI in [Native CLI Quickstart](./cli-quickstart.md).
- Serve a native JSON API in [Build an HTTP Server](./http-server.md).
- Read the full [Packages Reference](https://docs.moonbitlang.com/en/latest/language/packages.html), [Module Manifest Reference](https://docs.moonbitlang.com/en/latest/toolchain/moon/module.html), and [Package Manifest Reference](https://docs.moonbitlang.com/en/latest/toolchain/moon/package.html).
