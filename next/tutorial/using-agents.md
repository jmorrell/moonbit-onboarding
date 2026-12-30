# Working with Coding Agents

MoonBit evolved alongside coding agents.
Its design gives agents the context and tools they need to work faster and more accurately.
This guide covers the built-in files and CLI commands that help agents navigate, edit, and verify MoonBit code.
The examples below use the `username/greeter` module from [Modules, Packages, and Imports](./create-module.md).

## `AGENTS.md` Out of the Box

`moon new` creates an `AGENTS.md` file in every new module root.
It summarizes package structure (`moon.mod`, `moon.pkg`, `_test.mbt`, and `_wbtest.mbt`), `///|` top-level block separators, and core commands.
It also links to the official MoonBit skills catalog at [github.com/moonbitlang/skills](https://github.com/moonbitlang/skills).

## Compact Package Interfaces (`moon info`)

Run `moon info` to generate a compact `pkg.generated.mbti` interface file for each package.
An agent can read `.mbti` files instead of scanning every `.mbt` file in the module.
After a refactor, run `git diff '*.mbti'` to confirm that public APIs did not change unexpectedly.

Here is the generated interface for `username/greeter/greet`:

```{literalinclude} /sources/create-module/greet/pkg.generated.mbti
:language: moonbit
:caption: greet/pkg.generated.mbti
```

## Navigate Code with `moon ide`

In most languages, coding agents search the filesystem and read many files to gather context.
Agents can use `moon ide` for compiler-aware navigation instead of text search.
These commands help agents understand a codebase quickly without burning a lot of tokens.
Run these commands from inside a MoonBit module root.

### Summarize a File or Package

Run `moon ide outline ./greet` to list top-level declarations in the `greet` package without reading every function body:

```bash
moon ide outline ./greet
```

Output excerpt:

```text
greet.mbt:
 2 |using @fmt {shout}
   |...
 5 |#derive(Eq, Debug)
 6 |pub(all) suberror GreetingError {
   |...
31 |fn clean_name(raw : String) -> String {
   |...
36 |pub fn greet(name : String) -> String raise GreetingError {
   |...
```

Pass a single file path (such as `moon ide outline ./greet/greet.mbt`) to limit the output to one file.

### Search Exported APIs with `moon ide doc`

Search exported APIs from the current module, `moonbitlang/core`, and `mooncakes.io` registry packages:

```bash
moon ide doc '@json'
```

Output excerpt:

```text
package "moonbitlang/core/json"

pub let null : Json
pub fn[T : FromJson] from_json(Json, path? : DecodeContext) -> T raise JsonDecodeError
pub fn json_inspect(&ToJson, content? : Json, loc~ : SourceLoc, args_loc~ : ArgsLoc) -> Unit raise InspectError
pub fn parse(StringView, max_nesting_depth? : Int32, reject_duplicate_keys? : Bool, preserve_number_repr? : Bool) -> Json raise ParseError
pub fn[T : ToJson] to_json(T) -> Json
pub fn valid(StringView) -> Bool
```

Use `moon ide doc 'String::length'` or `moon ide doc '*parse*'` to narrow the lookup.

### Jump to Definitions, References, Types, and Renames

Pass `--loc` with a file path or a 1-based `path:line[:col]` position to narrow each lookup.

**`peek-def`**: resolve a definition and print its surrounding source context.

```bash
moon ide peek-def greet --loc ./greet/greet.mbt
```

Output:

```text
Found 1 symbols matching 'greet':

`pub fn greet` in package username/greeter/greet at .../greet/greet.mbt:35-42
35 | ///|
   | pub fn greet(name : String) -> String raise GreetingError {
   |   let clean = clean_name(name)
   |   if clean.length() == 0 {
   |     raise EmptyName
   |   }
   |   shout("Hello, \{clean}")
   | }
```

**`find-references`**: list usages across the module and tests.

```bash
moon ide find-references greet --loc ./greet/greet.mbt:36
```

Output:

```text
Found 3 references for symbol 'greet':
.../greet/greet.mbt:49:17-49:22:
   |   name : String,
   |   count_text : String,
   | ) -> Greeting raise GreetingError {
49 |   let message = greet(name)
   |                 ^^^^^
   |   let repeat = @string.parse_int(count_text) catch {
   |     _ => raise InvalidRepeat(count_text)

.../greet/greet_test.mbt:3:24-3:29:
  | ///|
  | test "greet formats a name" {
3 |   let message = @greet.greet("  Ada  ")
  |                        ^^^^^
  |   inspect(message, content="HELLO, ADA!")
  | }

.../greet/greet_test.mbt:20:20-20:25:
   | ///|
   | test "greet raises EmptyName on blank input" {
   |   let outcome = try {
20 |     let _ = @greet.greet("   ")
   |                    ^^^^^
   |     "ok"
   |   } catch {
```

**`hover`**: print type signatures and doc comments at a `path:line[:col]` position.

```bash
moon ide hover greet --loc ./greet/greet.mbt:36
```

Output:

````text
}

///|
pub fn greet(name : String) -> String raise GreetingError {
       ^^^^^
       ```moonbit
       fn greet(name : String) -> String raise GreetingError
       ```
  let clean = clean_name(name)
  if clean.length() == 0 {
````

**`rename`**: print a patch-style diff by default, or pass `--apply` to rewrite files in place.

```bash
moon ide rename greet format_greeting --loc ./greet/greet.mbt:36
```

Output:

```text
*** Begin Patch
*** Update File: .../greet/greet.mbt
@@
 }
 
 ///|
-pub fn greet(name : String) -> String raise GreetingError {
+pub fn format_greeting(name : String) -> String raise GreetingError {
   let clean = clean_name(name)
   if clean.length() == 0 {
     raise EmptyName
@@
   name : String,
   count_text : String,
 ) -> Greeting raise GreetingError {
-  let message = greet(name)
+  let message = format_greeting(name)
   let repeat = @string.parse_int(count_text) catch {
     _ => raise InvalidRepeat(count_text)
   }
*** Update File: .../greet/greet_test.mbt
@@
 ///|
 test "greet formats a name" {
-  let message = @greet.greet("  Ada  ")
+  let message = @greet.format_greeting("  Ada  ")
   inspect(message, content="HELLO, ADA!")
 }
 
@@
 ///|
 test "greet raises EmptyName on blank input" {
   let outcome = try {
-    let _ = @greet.greet("   ")
+    let _ = @greet.format_greeting("   ")
     "ok"
   } catch {
     @greet.GreetingError::EmptyName => "empty"
*** End Patch
```

Pass `--json` to `peek-def`, `find-references`, or `hover` when an agent parses structured output:

```bash
moon ide peek-def greet --loc ./greet/greet.mbt --json
```

Output:

```json
[{"path":".../greet/greet.mbt","range":"36:8-36:13"}]
```

## Look Up Compiler Diagnostics Offline

Use `moon explain` to inspect compiler warnings, error codes, and attributes without network access.

List all diagnostic codes and attributes:

```bash
moon explain --diagnostic
moon explain --attribute
```

Inspect one diagnostic code:

```bash
moon explain --diagnostic E0025
```

Output excerpt:

```text
# E0025

Warning name: `test_unqualified_package`

Using implicitly imported API in test.

This warning is enabled by default. It is emitted when a test uses an API that
is implicitly imported. Prefer adding an explicit import or qualifying the name
to make the dependency clear.
```

Inspect one attribute:

```bash
moon explain --attribute derive
```

Output excerpt:

```text
# Derive Attribute

Use `#derive(...)` before a type definition to generate implementations of
supported traits. Each field must satisfy the requirements of the derived
trait.
```

The `derive` output also notes that `moon fmt` migrates older trailing `derive(...)` syntax.

## Verify and Format Changes

Ask your agent to run these checks when finishing a task or before opening a pull request:

```bash
moon check --deny-warn
moon test --deny-warn
moon info && moon fmt
```

1. `moon check --deny-warn` type-checks all packages and rejects warnings.
2. `moon test --deny-warn` runs white-box and black-box tests.
3. `moon info && moon fmt` updates `.mbti` interfaces and formats manifests and source files.

### Why `///|` Helps Agents Edit Safely

MoonBit separates declarations with the `///|` top-level block separator.
Block order inside a package does not matter, and the compiler parses each block independently.
An agent can edit or move one declaration block without breaking surrounding code.

### Snapshot Tests vs. Assertions

Choose assertions or snapshots based on how likely the output is to change:

- Use `assert_eq` or `assert_true` for stable, exact results.
- Use `inspect(value, content="...")` or `debug_inspect(value, content="...")` (with `#derive(Debug)`) for structured output.
- Run `moon test --update` to refresh snapshot `content` strings after an intentional change.
- Review updated snapshots in `git diff` before committing.

### Check Test Coverage

Run `moon coverage analyze` to instrument tests and list uncovered lines:

```bash
moon coverage analyze
```

Output from `username/greeter`:

```text
Total: 5 uncovered line(s) in 2 file(s)
```

It reports 2 uncovered error branches in `greet/greet.mbt` and 3 uncovered lines in `main.mbt`.
Redirect output with `moon coverage analyze > uncovered.log` when an agent inspects a large module.

## Prevent Pre-1.0 Syntax Hallucinations

Older models trained on pre-1.0 MoonBit code often emit outdated syntax.
Give your agent these three references:

- Single-file Markdown docs at [docs.moonbitlang.com/en/latest/llms.txt](https://docs.moonbitlang.com/en/latest/llms.txt).
- Local package and standard library lookups via `moon ide doc`.
- Offline diagnostic and attribute docs via `moon explain`.

Watch for these five common pre-1.0 mistakes during code review:

| Pre-1.0 syntax (avoid) | MoonBit 1.0 syntax (use) |
| --- | --- |
| `moon.mod.json` / `moon.pkg.json` | `moon.mod` / `moon.pkg` |
| `fn Type::f[T](...)` | `fn[T] Type::f(...)` |
| `fn f() -> Int!Err` | `fn f() -> Int raise Err` |
| `struct S { ... } derive(Eq)` | `#derive(Eq)` before `struct S` |
| `fn T::op_add(...)` | `impl Add for T with add(...)` |

## Next Steps

- Follow [Build a CLI](./cli-quickstart.md) to build a native command-line tool.
- Serve a native JSON API in [Build an HTTP Server](./http-server.md).
