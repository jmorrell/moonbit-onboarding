# Modules, Packages, and Imports

Build a multi-package MoonBit module (`username/greeter`) using only the stable standard library.
This tutorial covers `moon.mod`, `moon.pkg`, package paths, aliases, `using`, visibility, typed errors, white-box tests, black-box tests, and `moon info`.

## Step 1: Create the Module and Inspect `moon.mod`

Create a new module named `greeter` and enter its directory:

```bash
moon new greeter
cd greeter
```

Replace `moon.mod` with the minimal module manifest below:

```{literalinclude} /sources/create-module/moon.mod
:language: moonbit
:caption: moon.mod
```

`moon.mod` defines the **module** root.
It declares three core things for your project:

- `name`: the module identifier (`username/greeter`).
- `version`: the semantic version string.
- `import`: external module dependencies added with `moon add` (none needed here).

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
All non-test `.mbt` files in the same package directory share one flat namespace.
Sibling `.mbt` files call each other's private and public definitions directly with no per-file `import` lines.

Create the `format` directory:

```bash
mkdir format
```

Create `format/moon.pkg`:

```{literalinclude} /sources/create-module/format/moon.pkg
:language: moonbit
:caption: format/moon.pkg
```

Create `format/format.mbt`:

```{literalinclude} /sources/create-module/format/format.mbt
:language: moonbit
:caption: format/format.mbt
```

Both `shout` and `badge` use `pub fn`, so other packages can call them.
Functions without `pub` stay private to the `format` package.

## Step 3: Import Packages in `moon.pkg`

Dependencies between packages live in `moon.pkg`, not at the top of `.mbt` files.
Both internal subpackages and standard library packages use the exact same `import` block.

Replace the root `moon.pkg`:

```{literalinclude} /sources/create-module/moon.pkg
:language: moonbit
:caption: moon.pkg
```

This manifest shows four core import rules:

- **Default alias:** The default alias is the last path segment.
  `"moonbitlang/core/string"` is referenced as `@string` in `.mbt` files.
- **Custom alias:** Add `@name` after the path string to override the default alias.
  `"username/greeter/format" @fmt` binds the package to `@fmt` instead of `@format`.
- **Test-only imports:** `import { ... } for "test"` applies only to black-box tests (`*_test.mbt`).
  Use `for "wbtest"` for white-box tests (`*_wbtest.mbt`).
- **Builtins and prelude:** Compiler builtins (`Int32`, `String`, `Bool`, `Unit`) work without an import.
  So do `prelude` items (`Array`, `Option`, `Result`, `println`, `inspect`).
  Every other `moonbitlang/core/*` package requires an explicit entry in `moon.pkg`.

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

A `pub struct` cannot be constructed outside its package.
Use `pub struct` when you want callers to construct values only through your helper functions.
Use `pub(all) struct` when callers should build struct literals directly.

MoonBit functions report recoverable failures with `suberror` and `raise`:

- Define a typed error with `pub(all) suberror GreetingError`.
- Annotate fallible functions with `-> ReturnType raise GreetingError`.
- Call `raise EmptyName` to abort and return the error.
- Handle errors at the call site with `try { ... } catch { ... }`.

Replace `greeter.mbt` with the complete library implementation:

```{literalinclude} /sources/create-module/greeter.mbt
:language: moonbit
:caption: greeter.mbt
```

Notice how each visibility level works in `greeter.mbt`:

- `clean_name` has no `pub` modifier, so only the root package can call it.
- `Greeting` uses `pub(all) struct`, so tests and callers can construct `{ message: ..., repeat: ... }`.
- `Summary` uses `pub struct`, so callers can read `summary.text` and `summary.count`, but must call `build_summary` to create one.
- `pub extend ... with Eq::{equal, not_equal}` exposes the derived `Eq` methods outside the package.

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

Run checks, tests, and the executable from the module root:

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
Code in `username/greeter/internal/parser` can be imported only by `username/greeter` and its subpackages.
External modules cannot import any package under `internal/`.

## Next Steps

- Build a tiny `.wasm` library in [Compile to WebAssembly (WasmGC)](./wasm-quickstart.md).
- Build a native CLI in [Native CLI Quickstart](./cli-quickstart.md).
- Read the full [Packages Reference](https://docs.moonbitlang.com/en/latest/language/packages.html), [Module Manifest Reference](https://docs.moonbitlang.com/en/latest/toolchain/moon/module.html), and [Package Manifest Reference](https://docs.moonbitlang.com/en/latest/toolchain/moon/package.html).
