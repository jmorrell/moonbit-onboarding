# MoonBit for Go Developers

Map Go modules, interfaces, error handling, and tests to MoonBit 1.0.

## Quick Comparison

| Concept | Go | MoonBit |
| --- | --- | --- |
| Module root | `go.mod` | `moon.mod` |
| Package unit | One directory, shared namespace | One directory with `moon.pkg`, shared namespace |
| Internal packages | `.../internal/...` | `.../internal/...` (same visibility rule) |
| Exported symbol | Uppercase initial (`Greet`) | Explicit modifier (`pub` or `pub(all)`) |
| Variable mutability | Mutable by default (`x := 1`) | Immutable by default (`let` vs `let mut`) |
| Tagged unions | Interface + type switch | `enum` + exhaustive `match` |
| Error handling | `(T, error)` + `if err != nil` | `raise ErrorType` + `catch` |
| Interfaces / Traits | Implicit structural `interface` | Explicit `trait` + `impl` |
| Tests | `foo_test.go` (`package foo` / `foo_test`) | `foo_wbtest.mbt` (white-box) / `foo_test.mbt` (black-box) |

## Shared Module and Package Philosophy

Go developers already know MoonBit's core project model:

- `moon.mod` matches `go.mod`: one module root, one module path (`owner/project`), and module-level external dependencies (`moon add`).
- Every package directory with a `moon.pkg` file compiles its `.mbt` files as one shared namespace.
- Sibling `.mbt` files in the same directory share private definitions directly without importing each other.
- Only the parent package and its subpackages can import packages under `internal/`.

The main difference is where imports live.
Do not write `import` blocks in `.mbt` files.
Declare package imports once in `moon.pkg`, then call `@alias.symbol`.

## Visibility and Immutability

Go controls exports through capitalization.
MoonBit uses lowercase names with explicit visibility modifiers:

- No modifier on a function means private to the package.
- `pub fn` exports a function.
- `pub struct` exports a **read-only** type (callers can read fields, but cannot construct it).
- `pub(all) struct` exports a constructible type.

Variables are immutable by default (`let`).
Use `let mut` only when you need to reassign a variable.

## Sum Types (`enum`) and Exhaustive `match`

Instead of marker interfaces and runtime type switches, MoonBit provides tagged `enum` types checked at compile time.

```{code-block} go
:caption: Go
type Status interface{ isStatus() }
type Running struct{ PID int32 }
type Stopped struct{}

func statusText(s Status) string {
    switch v := s.(type) {
    case Running:
        return fmt.Sprintf("running (pid %d)", v.PID)
    case Stopped:
        return "stopped"
    default:
        return "unknown"
    }
}
```

```{code-block} moonbit
:caption: MoonBit
:class: top-level
///|
pub(all) enum Status {
  Running(Int32)
  Stopped
}

///|
pub fn status_text(status : Status) -> String {
  match status {
    Running(pid) => "running (pid \{pid})"
    Stopped => "stopped"
  }
}
```

If you add a new variant to `Status`, the compiler flags every `match` expression that forgets to handle it.

## Checked Errors (`raise` / `catch`) vs. `(T, error)`

Go returns `(T, error)` and requires `if err != nil` at every call site.
MoonBit checks errors in the function signature with `raise`.
Unhandled errors propagate automatically inside `raise` functions, or you handle them inline with `catch`.

```{code-block} go
:caption: Go
func validatePort(port int32) (int32, error) {
    if port <= 0 || port > 65535 {
        return 0, fmt.Errorf("invalid port %d", port)
    }
    return port, nil
}

func safePort(port int32) int32 {
    p, err := validatePort(port)
    if err != nil {
        return 8080
    }
    return p
}
```

```{code-block} moonbit
:caption: MoonBit
:class: top-level
///|
pub(all) suberror ConfigError {
  InvalidPort(Int32)
}

///|
pub fn validate_port(port : Int32) -> Int32 raise ConfigError {
  if port <= 0 || port > 65535 {
    raise InvalidPort(port)
  }
  port
}

///|
pub fn safe_port(port : Int32) -> Int32 {
  validate_port(port) catch {
    InvalidPort(_) => 8080
  }
}
```

## Generics and Traits vs. Go Interfaces

A Go type satisfies an interface implicitly by defining matching methods.
In MoonBit, declare interfaces with `trait` and implement them explicitly with `impl`.

```{code-block} go
:caption: Go
type Describable interface {
    Describe() string
}

func printSummary[T Describable](item T) string {
    return "service=" + item.Describe()
}
```

```{code-block} moonbit
:caption: MoonBit
:class: top-level
///|
pub(all) struct ServerConfig {
  host : String
  port : Int32
}

///|
pub(open) trait Describable {
  fn describe(Self) -> String
}

///|
pub impl Describable for ServerConfig with fn describe(self) {
  "\{self.host}:\{self.port}"
}

///|
pub fn[T : Describable] print_summary(item : T) -> String {
  "service=" + item.describe()
}
```

## White-Box and Black-Box Tests

Go separates internal and external tests using `package foo` versus `package foo_test` inside `*_test.go`.
MoonBit uses two file suffixes:

- `*_wbtest.mbt` (white-box): runs inside the package scope and can call private helpers directly.
- `*_test.mbt` (black-box): runs outside the package scope and accesses exported items via `@pkg.`.

```{code-block} moonbit
:caption: Black-box test (go_test.mbt)
:class: top-level
///|
test "black-box test checks public API" {
  let cfg : @go.ServerConfig = { host: "127.0.0.1", port: 8080, }
  inspect(@go.safe_port(0), content="8080")
  inspect(@go.print_summary(cfg), content="service=127.0.0.1:8080")
}
```

Run `moon test` to execute all tests, and `moon test --update` to refresh `inspect` snapshots.

## Next Steps

- Build a multi-package module in [Modules, Packages, and Imports](./create-module.md).
- Build a native CLI in [Native CLI Quickstart](./cli-quickstart.md).
- Read the [Packages Reference](https://docs.moonbitlang.com/en/latest/language/packages.html) and [Testing Reference](https://docs.moonbitlang.com/en/latest/language/tests.html).
