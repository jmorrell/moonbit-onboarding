# Build an HTTP Server

Build a native MoonBit HTTP JSON API with zero external dependencies.
This guide uses the same root executable and subpackage layout as [Build a CLI](./cli-quickstart.md):

- Put JSON types, validation, and store logic in the `api/` library subpackage.
- Return typed responses from `api/` so tests need no sockets.
- Keep the root executable (`main.mbt`) thin: bind the socket and dispatch routes there.
- Use `moonbitlang/core/async/http` for native async serving.

## Prerequisites

- Install the MoonBit toolchain (`moon`, `moonc`, and `moonrun`).
- Install a C compiler (such as `clang` or `gcc`) for the `native` target.
- Install `curl` (optional) to test endpoints from the terminal.

## Step 1: Create the Module and Configure `moon.mod`

Create a new module named `http_server` and enter its directory:

```bash
moon new http_server && cd http_server
```

```{note}
As in the [5-Minute Quickstart](./quickstart.md), this guide assumes the minimal flat `moon new` layout (`.gitignore`, `AGENTS.md`, `moon.mod`, `moon.pkg`, and `main.mbt`).
```

Replace `moon.mod` to set `preferred_target = "native"`:

```{literalinclude} /sources/http-server/moon.mod
:language: moonbit
:caption: moon.mod
```

With this setting, `moon check`, `moon test`, and `moon run` default to the `native` target.

## Step 2: Create the Pure `api/` Library Package

Create the `api` directory for your JSON types, store, and handlers:

```bash
mkdir api
```

Create `api/moon.pkg` to import only `moonbitlang/core/json`:

```{literalinclude} /sources/http-server/api/moon.pkg
:language: moonbit
:caption: api/moon.pkg
```

`moonbitlang/core/json` ships in the standard library, so you do not need `moon add`.
Because `api/` uses no async IO, it stays free of experimental package options.

The `api` package defines the data types, in-memory store, and request handlers.
Each handler returns an `ApiResponse` with a status code, reason phrase, and JSON body.

Create `api/api.mbt`:

```{literalinclude} /sources/http-server/api/api.mbt
:language: moonbit
:caption: api/api.mbt
```

Key details in `api/api.mbt`:

- `#derive(...)` generates `Eq`, `ToJson`, and `FromJson` for `Item`, and `FromJson` for `CreateItemRequest`.
- `pub extend` exposes derived trait functions as public methods, such as `item.to_json()` and `Item::from_json`.
- `pub(all)` lets callers construct `Item`, `CreateItemRequest`, and `ApiResponse` directly. `ItemStore` uses `pub` instead, so callers construct it with `ItemStore::new()`.
- `mut next_id` makes that field mutable. Struct fields are immutable by default, so `mut` lets `add_item` increment the ID.
- `ToJson::to_json(self.items)` serializes the `Array[Item]` into a JSON array.
- `catch` in `create_item` handles JSON syntax and decoding errors, returning `400 Bad Request`.
- `request.name.trim().to_owned()` strips whitespace from the `StringView` slice and returns a `String`.
- `create_item` rejects empty trimmed names with `400 Bad Request`, stores valid items, and returns `201 Created`.

## Step 3: Test Without Sockets

Because handlers return `ApiResponse` values, black-box tests need no listening socket.
In `api/api_test.mbt`, MoonBit imports the `api` package automatically as `@api`.

Create `api/api_test.mbt`:

```{literalinclude} /sources/http-server/api/api_test.mbt
:language: moonbit
:caption: api/api_test.mbt
```

Run checks and tests from the module root:

```bash
moon check --deny-warn
moon test --deny-warn
```

All four tests pass without opening a port.

## Step 4: Wire Up the Root Executable

The root package builds the executable binary and imports the async HTTP packages.
`pkgtype(kind: "executable")` marks the root package as a runnable binary.
`"username/http_server/api"` imports the `api/` package automatically as `@api`.
If your `moon.mod` uses a different `name`, substitute it in the import path.
`moonbitlang/core/async` subpackages are experimental, so the root `moon.pkg` sets `options("allow-experimental-packages": true)`.
Keeping that option at the root keeps `api/` free of experimental dependencies.

Replace `moon.pkg`:

```{literalinclude} /sources/http-server/moon.pkg
:language: moonbit
:caption: moon.pkg
```

Replace `main.mbt` to bind `127.0.0.1:8080` and route requests to `@api`:

```{literalinclude} /sources/http-server/main.mbt
:language: moonbit
:caption: main.mbt
```

Key details in `main.mbt`:

- `let store = @api.ItemStore::new()` keeps all item state in memory, since this tutorial does not connect to a database.
  Items reset whenever you restart the server.
- Declaring `async fn main` starts the native async runtime automatically.
- `catch` handles bind failures on startup and falls back to `""` if reading a request body fails.
- `match (request.meth, request.path)` dispatches each route to the library.
- `send_api_response` writes the status, reason phrase, headers, and JSON body.

## Step 5: Run, Build, and Test Live Endpoints

Start the server from the module root:

```bash
moon run .
```

The server prints `listening on http://127.0.0.1:8080`.
Leave it running and open a second terminal.

Test each endpoint with `curl`:

```bash
curl -i http://127.0.0.1:8080/health
curl -i http://127.0.0.1:8080/items
curl -i -X POST http://127.0.0.1:8080/items \
  -H "Content-Type: application/json" \
  -d '{"name":"Write docs"}'
curl -i http://127.0.0.1:8080/items
curl -i -X POST http://127.0.0.1:8080/items \
  -H "Content-Type: application/json" \
  -d '{"name":"   "}'
curl -i -X POST http://127.0.0.1:8080/items \
  -H "Content-Type: application/json" \
  -d '{"name":'
curl -i http://127.0.0.1:8080/missing
```

Expected endpoint responses:

| Request | Status | Response body |
| --- | --- | --- |
| `GET /health` | `200 OK` | `{"status":"ok"}` |
| `GET /items` (initial) | `200 OK` | `[]` |
| `POST /items` (`{"name":"Write docs"}`) | `201 Created` | `{"id":1,"name":"Write docs"}` |
| `GET /items` (after create) | `200 OK` | `[{"id":1,"name":"Write docs"}]` |
| `POST /items` (`{"name":"   "}`) | `400 Bad Request` | `{"error":"name is required"}` |
| `POST /items` (`{"name":`) | `400 Bad Request` | `{"error":"invalid json"}` |
| `GET /missing` | `404 Not Found` | `{"error":"not found"}` |

Stop the server with `Ctrl-C` when you finish testing.

Build a native binary:

```bash
moon build --target native
```

MoonBit writes the executable to `_build/native/debug/build/http_server.exe` (even on macOS and Linux).

Your finished module layout looks like this:

```text
http_server
├── .gitignore
├── AGENTS.md
├── api
│   ├── api.mbt
│   ├── api_test.mbt
│   └── moon.pkg
├── main.mbt
├── moon.mod
└── moon.pkg
```

## Next Steps

- Compile a MoonBit library to `.wasm` in [Compile to WebAssembly (WasmGC)](./wasm-quickstart.md).
- Share one validation package across `js` and `native` targets in [Fullstack in One Module](./fullstack-one-project.md).
- Read the [Async Reference](https://docs.moonbitlang.com/en/latest/language/async-experimental.html) and [Moon CLI Commands Reference](https://docs.moonbitlang.com/en/latest/toolchain/moon/commands.html).
