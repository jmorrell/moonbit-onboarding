# MoonBit for TypeScript Developers

Map common TypeScript syntax, types, and project files to MoonBit 1.0.

## Quick Comparison

| Concept | TypeScript | MoonBit |
| --- | --- | --- |
| Immutable binding | `const x = 1` | `let x = 1` |
| Mutable binding | `let x = 1` | `let mut x = 1` |
| Numbers | `number` (float64) | `Int32` (`Int`), `Int64`, `Double`, `Float` |
| Text and booleans | `string`, `boolean` | `String`, `Bool` |
| No return value | `void` | `Unit` (value `()`) |
| Nullable value | `User \| undefined` | `User?` (`Option[User]`: `Some(u)` or `None`) |
| Object shape | `interface` / `type` | `struct` |
| Discriminated union | `type S = ... \| ...` | `enum` with exhaustive `match` |
| Errors | `throw` / `try...catch` | `suberror` + `raise` + `catch` |
| Package manifest | `package.json` | `moon.mod` (module) + `moon.pkg` (package) |
| Imports | `import { f } from "./mod"` | `import { "mod/pkg" }` in `moon.pkg` + `@pkg.f` |
| Build targets | JS runtimes | `wasm-gc`, `wasm`, `js`, `native` |

## Variables and Primitive Types

Bindings are immutable by default.
Add `mut` when you need to reassign a variable.

```{code-block} typescript
:caption: TypeScript
const host = "localhost";
let retries = 3;
retries = retries + 1;
```

```{code-block} moonbit
:caption: MoonBit
:class: expr
let host = "localhost"
let mut retries = 3
retries = retries + 1
```

Integer literals default to `Int32` (32-bit signed integer; `Int` is an alias).
Floating-point literals default to `Double` (64-bit IEEE 754).
String interpolation uses `\{expr}` instead of `${expr}`.

## Structs, Enums, and `match`

MoonBit replaces TypeScript interfaces and discriminated unions with `struct` and `enum`.
`match` checks every variant at compile time.

```{code-block} typescript
:caption: TypeScript
interface User {
  id: number;
  name: string;
}

type ApiState =
  | { kind: "loading" }
  | { kind: "ready"; user: User }
  | { kind: "failed"; message: string };

function describeState(state: ApiState): string {
  switch (state.kind) {
    case "loading": return "loading";
    case "ready": return `user: ${state.user.name}`;
    case "failed": return `error: ${state.message}`;
  }
}
```

```{code-block} moonbit
:caption: MoonBit
:class: top-level
///|
pub(all) struct User {
  id : Int32
  name : String
}

///|
pub(all) enum ApiState {
  Loading
  Ready(User)
  Failed(String)
}

///|
pub fn describe_state(state : ApiState) -> String {
  match state {
    Loading => "loading"
    Ready(user) => "user: \{user.name}"
    Failed(msg) => "error: \{msg}"
  }
}
```

`pub(all)` lets other packages construct these types; plain `pub` makes fields read-only outside the package.

## Nullability (`T?` and `Option`)

MoonBit has no `null` or `undefined`.
Write `T?` (shorthand for `Option[T]`) when a value may be absent.

```{code-block} typescript
:caption: TypeScript
function userLabel(user: User | undefined): string {
  return user ? user.name : "anonymous";
}
```

```{code-block} moonbit
:caption: MoonBit
:class: top-level
///|
pub fn user_label(user : User?) -> String {
  match user {
    Some(u) => u.name
    None => "anonymous"
  }
}
```

## Checked Errors (`suberror`, `raise`, `catch`)

TypeScript `throw` values are untyped in function signatures.
MoonBit functions declare checked error types with `raise`, and callers handle them with `catch`.

```{code-block} typescript
:caption: TypeScript
function parsePort(raw: string): number {
  if (raw.length === 0) throw new Error("empty");
  return 8080;
}

function safePort(raw: string): number {
  try {
    return parsePort(raw);
  } catch {
    return 3000;
  }
}
```

```{code-block} moonbit
:caption: MoonBit
:class: top-level
///|
pub(all) suberror ParseError {
  EmptyInput
}

///|
pub fn parse_port(raw : String) -> Int32 raise ParseError {
  if raw.length() == 0 {
    raise EmptyInput
  }
  8080
}

///|
pub fn safe_port(raw : String) -> Int32 {
  parse_port(raw) catch {
    EmptyInput => 3000
  }
}
```

## Functions and Pipelines (`|>`)

The pipe operator `|>` passes the left expression as the first argument to the right function.

```{code-block} moonbit
:caption: MoonBit
:class: top-level
///|
fn double(n : Int32) -> Int32 {
  n * 2
}

///|
fn add_one(n : Int32) -> Int32 {
  n + 1
}

///|
pub fn pipeline_demo(n : Int32) -> Int32 {
  n |> double |> add_one
}
```

## Modules, Packages, and Imports

TypeScript resolves per-file ES `import` paths relative to files or `node_modules`.
MoonBit organizes code by package directories:

- `moon.mod` at the project root replaces `package.json` for module name and external dependencies (`moon add`).
- `moon.pkg` inside each directory declares which packages that directory imports.
- All `.mbt` files in one directory share one flat namespace with no per-file `import` lines.
- Call imported items through `@alias.symbol` (for example `@json.parse`).

## Testing and Targets

MoonBit includes a built-in test runner and snapshot testing:

```{code-block} moonbit
:caption: White-box test (app_wbtest.mbt)
:class: top-level
///|
test "pipeline_demo doubles and adds one" {
  inspect(pipeline_demo(5), content="11")
}
```

Put white-box tests in `*_wbtest.mbt` and black-box tests (using `@pkg.`) in `*_test.mbt`.
Run tests with `moon test`, and update snapshots with `moon test --update`.
Compile the same module to JavaScript (`--target js`), WebAssembly (`--target wasm-gc`), or native binaries (`--target native`).

## Next Steps

- Learn packages and visibility in [Modules, Packages, and Imports](./create-module.md).
- Export MoonBit to JavaScript via WebAssembly in [Compile to WebAssembly (WasmGC)](./wasm-quickstart.md).
- Build a shared `js` + `native` app in [Fullstack in One Module](./fullstack-one-project.md).
