# MoonBit for Rust Developers

Map Rust ownership, visibility, traits, errors, and module layout to MoonBit 1.0.

## Quick Comparison

| Concept | Rust | MoonBit |
| --- | --- | --- |
| Memory management | Ownership and borrow checker | Managed GC (`wasm-gc`, `js`) or RC (`native`, `wasm`) |
| Bindings | `let x = 1; let mut y = 2;` | `let x = 1` / `let mut y = 2` |
| 32-bit signed integer | `i32` | `Int32` (`Int`) |
| Semicolons | Required on statements | Optional (newline-terminated) |
| Public constructible struct | `pub struct S { pub x: i32 }` | `pub(all) struct S { x : Int32 }` |
| Read-only public struct | Private fields + getters | `pub struct S { x : Int32 }` |
| Generics syntax | `fn f<T: Display>(x: T)` | `fn[T : Show] f(x : T)` |
| Open trait | `pub trait T { ... }` | `pub(open) trait T { ... }` |
| Sealed trait | Private supertrait pattern | `pub trait T { ... }` (sealed by default) |
| Error propagation | `Result<T, E>` + `?` | `raise E` (automatic propagation) + `catch` |
| Module manifest | `Cargo.toml` + `mod`/`use` | `moon.mod` + `moon.pkg` + `@alias` |

## Memory Model and Bindings

MoonBit has no borrow checker, lifetimes, or `&mut` references.
Memory uses the host garbage collector on `wasm-gc` and `js`, or MoonBit's runtime on `native` and `wasm`.

Bindings match Rust's mutability rules: immutable by default with `let`, mutable with `let mut`.

## Structs, Enums, and `match`

Structs and tagged enums follow the same algebraic data model as Rust, with exhaustive `match`.

```{code-block} rust
:caption: Rust
pub enum Shape {
    Circle(f64),
    Rect(f64, f64),
}

pub fn area(shape: Shape) -> f64 {
    match shape {
        Shape::Circle(r) => 3.14 * r * r,
        Shape::Rect(w, h) => w * h,
    }
}
```

```{code-block} moonbit
:caption: MoonBit
:class: top-level
///|
pub(all) enum Shape {
  Circle(Double)
  Rect(Double, Double)
}

///|
pub fn area(shape : Shape) -> Double {
  match shape {
    Circle(r) => 3.14 * r * r
    Rect(w, h) => w * h
  }
}
```

## Visibility Gotcha: `pub` vs. `pub(all)`

In Rust, `pub struct` with `pub` fields allows outside crates to construct values.
In MoonBit, `pub struct` is **read-only** outside its package.
External callers can read fields and match patterns, but cannot construct or mutate values.

Use `pub(all)` when callers outside the package should construct the type directly:

```{code-block} moonbit
:caption: MoonBit
:class: top-level
///|
pub(all) struct Point {
  x : Int32
  y : Int32
}

///|
pub struct Token {
  value : String
}

///|
pub fn issue_token(value : String) -> Token {
  { value, }
}
```

External callers can write `@pkg.Point::{ x: 3, y: 4 }` and read `token.value`, but must call `@pkg.issue_token("abc")` to create a `Token`.

## Generics and Traits

Type parameters sit in square brackets right after `fn`.
Traits follow the same visibility distinction as types:

- `pub trait` is **sealed**: callers can invoke its methods, but only the defining package can write `impl`.
- `pub(open) trait` is **open**: external packages can implement it for their own types (orphan rules still apply).

```{code-block} rust
:caption: Rust
pub fn format_pair<T: std::fmt::Display>(a: T, b: T) -> String {
    format!("({}, {})", a, b)
}

pub trait Renderable {
    fn render(&self) -> String;
}

impl Renderable for Point {
    fn render(&self) -> String {
        format!("point({}, {})", self.x, self.y)
    }
}
```

```{code-block} moonbit
:caption: MoonBit
:class: top-level
///|
pub fn[T : Show] format_pair(a : T, b : T) -> String {
  "(\{a}, \{b})"
}

///|
pub(open) trait Renderable {
  fn render(Self) -> String
}

///|
pub impl Renderable for Point with fn render(self) {
  "point(\{self.x}, \{self.y})"
}
```

Call trait methods via `Renderable::render(p)` or a `[T : Renderable]` bound; add `pub extend` to expose dot-call syntax.

## Checked Errors (`suberror`, `raise`, `catch`)

Rust returns `Result<T, E>` and propagates errors with `?`.
MoonBit annotates fallible functions with `raise ErrorType`.
Calling a `raise` function inside another `raise` function propagates the error automatically with no `?` suffix.

```{code-block} rust
:caption: Rust
pub enum MathError {
    DivByZero,
}

pub fn divide(a: i32, b: i32) -> Result<i32, MathError> {
    if b == 0 {
        return Err(MathError::DivByZero);
    }
    Ok(a / b)
}

pub fn divide_or_zero(a: i32, b: i32) -> i32 {
    divide(a, b).unwrap_or(0)
}
```

```{code-block} moonbit
:caption: MoonBit
:class: top-level
///|
pub(all) suberror MathError {
  DivByZero
}

///|
pub fn divide(a : Int32, b : Int32) -> Int32 raise MathError {
  if b == 0 {
    raise DivByZero
  }
  a / b
}

///|
pub fn divide_or_zero(a : Int32, b : Int32) -> Int32 {
  divide(a, b) catch {
    DivByZero => 0
  }
}
```

## Modules, Packages, and `///|` Blocks

Rust declares module trees in source files with `mod foo;` and imports symbols per file with `use`.
MoonBit derives package structure from directories:

- `moon.mod` plays the role of `Cargo.toml` for module metadata and external dependencies (`moon add`).
- Every directory with a `moon.pkg` file is one package; sibling `.mbt` files in that directory share one flat namespace.
- Declare package dependencies once in `moon.pkg`, then qualify calls with `@alias.item` (or shorten locally with `using @alias {item}`).
- `moon fmt` places a top-level block separator (`///|`) before each top-level declaration.

## Next Steps

- Build a multi-package module in [Modules, Packages, and Imports](./create-module.md).
- Follow [Build a CLI](./cli-quickstart.md) to build a native command-line tool.
- Read the [Packages and Access Control Reference](https://docs.moonbitlang.com/en/latest/language/packages.html).
