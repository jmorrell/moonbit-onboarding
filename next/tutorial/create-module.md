# Modules, Packages, and Imports

Build a multi-package MoonBit module (`username/greeter`) using only the standard library.
You will split code into packages, configure imports and visibility, handle typed errors, and write white-box and black-box tests.

## Step 1: Create the Module and Inspect `moon.mod`

Create a new module named `greeter` and enter its directory:

```bash
moon new greeter
cd greeter
```

Replace `moon.mod` with this module manifest:

```{literalinclude} /sources/create-module/moon.mod
:language: moonbit
:caption: moon.mod
```

`moon.mod` marks the **module** root and sets module-wide configuration:

- `name`: the module identifier (`username/greeter`), which prefixes every package import path inside the module.
- `version`: the semantic version string.
- `import` (omitted here): external module dependencies added with `moon add`.
- `preferred_target` (optional): the default target used when you omit `--target`.

Package-level imports and package options belong in each directory's `moon.pkg` file instead.

Every package inside this module gets its import path from `name` plus its directory path:

- The root directory is `"username/greeter"`.
- A `format/` subdirectory with a `moon.pkg` file is `"username/greeter/format"`.
- The `cmd/main/` directory is `"username/greeter/cmd/main"`.

After all steps, your source layout matches this tree:

```text
greeter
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

## Step 2: Create a Subpackage (`format/`)

A directory becomes a MoonBit **package** when it contains a `moon.pkg` file.
All non-test `.mbt` files in that directory share one flat namespace and one dependency list.
Sibling `.mbt` files call each other's private and public definitions directly, so `.mbt` files have no per-file `import` statements.

Create the `format` directory:

```bash
mkdir format
```

Create `format/moon.pkg`:

```{literalinclude} /sources/create-module/format/moon.pkg
:language: moonbit
:caption: format/moon.pkg
```

`format/moon.pkg` imports nothing yet, but its presence tells `moon` that `format/` is a separate package.

Create `format/format.mbt`:

```{literalinclude} /sources/create-module/format/format.mbt
:language: moonbit
:caption: format/format.mbt
```

Both `shout` and `badge` use `pub fn`, so other packages can call them.
Functions without `pub` stay private to the `format` package, and `\{tag}` interpolates variables into string literals.

## Step 3: Import Packages in `moon.pkg`

Declare every package dependency in `moon.pkg` so every `.mbt` file in the package shares the same imports.
Internal subpackages and standard library packages go in the same `import` block.

Replace the root `moon.pkg`:

```{literalinclude} /sources/create-module/moon.pkg
:language: moonbit
:caption: moon.pkg
```

These rules govern `moon.pkg` imports:

- **Default alias:** The last path segment becomes the `@alias`.
  Importing `"username/greeter/format"` exposes `@format.shout`, and `"moonbitlang/core/string"` exposes `@string`.
- **Custom alias:** Add `@name` after the path to override the default.
  `"username/greeter/format" @fmt` binds the package to `@fmt` instead of `@format`.
- **Test-only imports:** `import { ... } for "test"` applies only to black-box tests (`*_test.mbt`), and `for "wbtest"` applies only to white-box tests (`*_wbtest.mbt`).
- **Builtins and prelude:** Builtins (`Int32`, `String`, `Bool`, `Unit`) and prelude items (`Array`, `Option`, `Result`, `println`, `inspect`, `assert_eq`) need no import.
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
Use `pub struct` when you want callers to construct values only through your helper functions.
Use `pub(all) struct` when callers should build struct literals directly.

MoonBit functions report recoverable failures with `suberror` and `raise`:

- Define a typed error with `pub(all) suberror GreetingError`.
- Annotate fallible functions with `-> ReturnType raise GreetingError`.
- Call `raise EmptyName` to abort and return the error.
- Handle errors at the call site with `try { ... } catch { ... }`.

Replace `greeter.mbt` with the library code:

```{literalinclude} /sources/create-module/greeter.mbt
:language: moonbit
:caption: greeter.mbt
```

Key details in `greeter.mbt`:

- `clean_name` has no `pub` modifier, so only the root package can call it.
- `raw.trim()` returns a `StringView` slice, and `.to_owned()` converts it back into a `String`.
- `Greeting` uses `pub(all) struct`, so callers can construct `{ message: ..., repeat: ... }` directly.
- `Summary` uses `pub struct`, so callers read `summary.text` and `summary.count`, but call `build_summary` to construct one.
- `#derive(Eq, Debug)` generates equality and debug implementations, and `pub extend` promotes `equal` and `not_equal` into dot-callable methods.
- Inside `greet_many`, `greet(name)` propagates `GreetingError` automatically without a `try` block because `greet_many` also declares `raise GreetingError`.

## Step 5: White-Box Tests, Black-Box Tests, and Snapshots

MoonBit separates internal unit tests from public API tests by file suffix.

### White-Box Tests (`*_wbtest.mbt`)

White-box tests run inside the package scope.
They can call private functions like `clean_name` directly without a `@greeter.` prefix.

Replace `greeter_wbtest.mbt`:

```{literalinclude} /sources/create-module/greeter_wbtest.mbt
:language: moonbit
:caption: greeter_wbtest.mbt
```

### Black-Box Tests (`*_test.mbt`)

Black-box tests compile as an external caller of the package.
MoonBit imports the current package automatically as `@greeter`.
If you forget `pub` or `pub(all)` on an exported symbol, black-box tests catch the mistake immediately.

Replace `greeter_test.mbt`:

```{literalinclude} /sources/create-module/greeter_test.mbt
:language: moonbit
:caption: greeter_test.mbt
```

`@test.assert_eq` comes from `moonbitlang/core/test` and works on types deriving `Eq` and `Debug`; builtin `assert_eq` requires `Show`.

### Snapshot Tests (`inspect`)

`inspect(value, content="...")` compares `value`'s formatted string against `content`.
You can omit `content` when writing a new test, then let MoonBit fill it in:

```bash
moon test --update
```

Review the updated `content` strings in `git diff` to verify the recorded behavior.

## Step 6: Wire Up `cmd/main` and Inspect the API

Executable packages declare `pkgtype(kind: "executable")` in `moon.pkg` and import your library package by full path.

Replace `cmd/main/moon.pkg`:

```{literalinclude} /sources/create-module/cmd/main/moon.pkg
:language: moonbit
:caption: cmd/main/moon.pkg
```

Replace `cmd/main/main.mbt`:

```{literalinclude} /sources/create-module/cmd/main/main.mbt
:language: moonbit
:caption: cmd/main/main.mbt
```

Run checks, tests, and the executable from the module root (`--deny-warn` treats warnings as errors):

```bash
moon check --deny-warn
moon test --deny-warn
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
Check `pkg.generated.mbti` in pull requests to spot accidental API changes.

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
