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
Functions without `pub` stay private to the `format` package.

## Step 3: Create the `greet/` Package

Create a second library package named `greet/`:

```bash
mkdir greet
```

Create `greet/moon.pkg` (using your module's `name` if it differs from `username/greeter`):

```{literalinclude} /sources/create-module/greet/moon.pkg
:language: moonbit
:caption: greet/moon.pkg
```

The `import` block declares `"username/greeter/format"` (`@fmt`) and `"moonbitlang/core/string"` for every `.mbt` file in `greet/`.
The second `import` block adds `"moonbitlang/core/test"` only for black-box tests in `greet/`.

These rules govern `moon.pkg` imports:

- **Default alias:** The last path segment becomes the `@alias`.
  Importing `"username/greeter/format"` exposes `@format.shout`, and `"moonbitlang/core/string"` exposes `@string`.
- **Custom alias:** Add `@name` after the path to override the default.
  `"username/greeter/format" @fmt` binds the package to `@fmt` instead of `@format`.
- **Test-only imports:** `for "test"` applies only to black-box tests (`*_test.mbt`), and `for "wbtest"` applies only to white-box tests (`*_wbtest.mbt`).
- **Builtins and prelude:** Builtins (`Int32`, `String`, `Bool`, `Unit`) need no import.
  Prelude items (`Array`, `Option`, `Result`, `println`, `inspect`, `assert_eq`) also need no import.
  Other `moonbitlang/core/*` packages require an entry in `moon.pkg`.

```{tip}
Inside a `.mbt` file, you can shorten qualified calls with `using @fmt {shout}` (and then write `shout(...)` instead of `@fmt.shout(...)`).
Add `pub` (`pub using @fmt {shout}`) to re-export the symbol from your package.
```

Next, add `greet/greet.mbt` to the package.
Two MoonBit rules help explain the syntax below.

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

Create `greet/greet.mbt`:

```{literalinclude} /sources/create-module/greet/greet.mbt
:language: moonbit
:caption: greet/greet.mbt
```

Key details in `greet/greet.mbt`:

- `clean_name` has no `pub` modifier, so only the `greet` package can call it.
- `raw.trim()` returns a `StringView` slice, and `.to_owned()` converts it back into a `String`.
- `Greeting` uses `pub(all) struct`, so callers can construct `{ message: ..., repeat: ... }` directly.
- `Summary` uses `pub struct`, so callers read `summary.text` and `summary.count`, but call `build_summary` to construct one.
- `#derive(Eq, Debug)` generates equality and debug implementations.
- `pub extend` promotes `equal` and `not_equal` into dot-callable methods.
- Inside `greet_many`, `greet(name)` propagates `GreetingError` automatically because `greet_many` also declares `raise GreetingError`.

## Step 4: Let's Add Tests

At the end of the [5-Minute Quickstart](./quickstart.md), you put an inline `test` block inside `main.mbt`.
As a package grows, move tests into separate files named by suffix.
Test files can also use their own `for "test"` or `for "wbtest"` imports in `moon.pkg`.

### White-Box Tests (`*_wbtest.mbt`)

White-box tests run inside the package scope.
They can call private functions like `clean_name` directly without a `@greet.` prefix.

Create `greet/greet_wbtest.mbt`:

```{literalinclude} /sources/create-module/greet/greet_wbtest.mbt
:language: moonbit
:caption: greet/greet_wbtest.mbt
```

### Black-Box Tests (`*_test.mbt`)

Black-box tests compile as an external caller of the package.
MoonBit imports the current package automatically as `@greet` (its last path segment).
If you forget `pub` or `pub(all)` on an exported symbol, black-box tests catch the mistake immediately.

Create `greet/greet_test.mbt`:

```{literalinclude} /sources/create-module/greet/greet_test.mbt
:language: moonbit
:caption: greet/greet_test.mbt
```

`@test.assert_eq` comes from `moonbitlang/core/test` and works on types deriving `Eq` and `Debug`.
Builtin `assert_eq` requires `Show`.

### Snapshot Tests (`inspect`)

You might have noticed `inspect` in a handful of the tests above.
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

## Step 5: Wire Up `main.mbt` and Inspect the Public API

Executable packages declare `pkgtype(kind: "executable")` in `moon.pkg` and import library packages by full path.

Update the root `moon.pkg` (using the exact `name` from your `moon.mod`):

```{literalinclude} /sources/create-module/moon.pkg
:language: moonbit
:caption: moon.pkg
```

Update `main.mbt`:

```{literalinclude} /sources/create-module/main.mbt
:language: moonbit
:caption: main.mbt
```

Run checks and execute the root package (`--deny-warn` treats warnings as errors):

```bash
moon check --deny-warn
moon run .
```

Expected output from `moon run .`:

```text
[GREET] HELLO, MOONBIT! (x2)
```

### Generate the Public API Summary (`moon info`)

Run `moon info` to generate a `pkg.generated.mbti` file for each package:

```bash
moon info
```

Each `pkg.generated.mbti` lists every public type, error, and function signature in that package.
Here is the generated file for `greet/`:

```{literalinclude} /sources/create-module/greet/pkg.generated.mbti
:language: moonbit
:caption: greet/pkg.generated.mbti
```

Checking `pkg.generated.mbti` diffs in pull requests makes accidental API changes easy to spot, especially when reviewing work from coding agents.
Agents can also read these compact interface files instead of scanning full packages (see [Working with Coding Agents](./using-agents.md)).
Package-level interfaces are also part of how MoonBit compiles packages independently and stays fast.

Your finished module layout looks like this:

```text
greeter
├── .gitignore
├── AGENTS.md
├── format
│   ├── format.mbt
│   ├── moon.pkg
│   └── pkg.generated.mbti
├── greet
│   ├── greet.mbt
│   ├── greet_test.mbt
│   ├── greet_wbtest.mbt
│   ├── moon.pkg
│   └── pkg.generated.mbti
├── main.mbt
├── moon.mod
├── moon.pkg
└── pkg.generated.mbti
```

### Other Common Project Layouts

This guide keeps the executable at the root so `moon run .` always works.
You will also see two other layouts in MoonBit repositories:

1. **Library at root + `cmd/main/`** (mooncakes.io libraries).
   A package cannot be both a library and an executable at once.
   Published libraries put the main library at the root so callers import `"alice/greeter"` instead of `"alice/greeter/greeter"`.
   Any CLI binary lives in `cmd/main/` and runs with `moon run cmd/main`.
2. **Clean root (no `.mbt` files at root).**
   Omit the root `moon.pkg` and put all packages in subdirectories (`cmd/main/`, `format/`, `greet/`).
   Alternatively, set `source = "src"` in `moon.mod` so `src/` becomes the root package `"alice/greeter"`.

## Step 6: External Dependencies and `internal/` Packages

### Adding External Dependencies (Two-Step Rule)

Adding a third-party package from [mooncakes.io](https://mooncakes.io) always takes two steps:

1. Run `moon add owner/module` from the module root to add the dependency to `moon.mod`.
2. Add `"owner/module/subpkg"` to the `import` block in each `moon.pkg` that uses it.

Standard library packages under `moonbitlang/core/*` ship with the toolchain and skip step 1.

### Hiding Implementation Packages with `internal/`

The directory name `internal/` is special-cased by the compiler.
Place private subpackages inside `internal/` to hide them from external callers.
Only `username/greeter` and its subpackages can import `username/greeter/internal/parser`.
The compiler rejects imports of any `internal/` package from outside the module.

## Next Steps

- Continue to [Working with Coding Agents](./using-agents.md) to navigate code and verify edits with coding agents.
- Follow [Build a CLI](./cli-quickstart.md) to build a native command-line tool.
- Serve a native JSON API in [Build an HTTP Server](./http-server.md).
- Read the full [Packages Reference](https://docs.moonbitlang.com/en/latest/language/packages.html), [Module Manifest Reference](https://docs.moonbitlang.com/en/latest/toolchain/moon/module.html), and [Package Manifest Reference](https://docs.moonbitlang.com/en/latest/toolchain/moon/package.html).
