# Build an HTTP Server

Build a native MoonBit HTTP JSON API with zero external dependencies.
This guide follows the same library and executable layout as [Native CLI Quickstart](./cli-quickstart.md):

- Put JSON types, validation, and store logic in the root library package.
- Return typed responses from the library so tests need no sockets.
- Keep `cmd/main` thin: bind the socket and dispatch routes there.
- Use `moonbitlang/core/async/http` for native async serving.

## Prerequisites

- Install the MoonBit toolchain (`moon`, `moonc`, and `moonrun`).
- Install a C compiler (such as `clang` or `gcc`) for the `native` target.
- Install `curl` (optional) to test endpoints from the terminal.

## Step 1: Create the Module

Create a new module named `http_server` and enter its directory:

```bash
moon new http_server
cd http_server
```

Delete the three starter source files:

```bash
rm http_server.mbt http_server_test.mbt http_server_wbtest.mbt
```

Keep the repository files (`.gitignore`, `.githooks/`, `.github/`, `AGENTS.md`, `LICENSE`, `README.mbt.md`).
After all steps, your source layout matches this tree:

```text
http_server
├── api.mbt
├── api_test.mbt
├── cmd
│   └── main
│       ├── main.mbt
│       └── moon.pkg
├── moon.mod
└── moon.pkg
```

## Step 2: Configure the Module and Root Package

Replace the module manifest `moon.mod` to set `preferred_target = "native"`:

```{literalinclude} /sources/http-server/moon.mod
:language: moonbit
:caption: moon.mod
```

With this setting, `moon check`, `moon test`, and `moon run` default to the `native` target.

Replace the root package manifest `moon.pkg` to import only `moonbitlang/core/json`:

```{literalinclude} /sources/http-server/moon.pkg
:language: moonbit
:caption: moon.pkg
```

`moonbitlang/core/json` ships in the standard library, so you do not need `moon add`.
The root package uses no async IO, so it needs no experimental package option.

## Step 3: Write the Pure API Library

The root package defines the data types, in-memory store, and request handlers.
Each handler returns an `ApiResponse` with a status code, reason phrase, and JSON body.

Create `api.mbt` in the module root:

```{literalinclude} /sources/http-server/api.mbt
:language: moonbit
:caption: api.mbt
```

Key details in `api.mbt`:

- `#derive(...)` generates `Eq`, `ToJson`, and `FromJson` for `Item`, and `FromJson` for `CreateItemRequest`.
- `pub extend` exposes derived trait functions as public methods, such as `item.to_json()` and `Item::from_json`.
- `pub(all)` lets callers construct `Item`, `CreateItemRequest`, and `ApiResponse` directly. `ItemStore` uses `pub` instead, so callers construct it with `ItemStore::new()`.
- `mut next_id` makes that field mutable. Struct fields are immutable by default, so `mut` lets `add_item` increment the ID.
- `ToJson::to_json(self.items)` serializes the `Array[Item]` into a JSON array.
- `catch` in `create_item` handles JSON syntax and decoding errors, returning `400 Bad Request`.
- `request.name.trim().to_owned()` strips whitespace from the `StringView` slice and returns a `String`.
- `create_item` rejects empty trimmed names with `400 Bad Request`, stores valid items, and returns `201 Created`.

## Step 4: Test Without Sockets

Because handlers return `ApiResponse` values, black-box tests need no listening socket.
In `*_test.mbt` files, MoonBit imports the root package automatically as `@http_server`.

Create `api_test.mbt` in the module root:

```{literalinclude} /sources/http-server/api_test.mbt
:language: moonbit
:caption: api_test.mbt
```

Run checks and tests from the module root:

```bash
moon check --deny-warn
moon test --deny-warn
```

All four tests pass without opening a port.

## Step 5: Wire Up `cmd/main`

The `cmd/main` package builds the executable binary and imports the async HTTP packages.
`pkgtype(kind: "executable")` marks it as a runnable binary.
`"username/http_server" @api` imports the root package under the custom alias `@api`.
`moonbitlang/core/async` subpackages are experimental, so `cmd/main/moon.pkg` sets `options("allow-experimental-packages": true)`.
Keeping that option in `cmd/main/moon.pkg` keeps your root library free of experimental dependencies.

Replace `cmd/main/moon.pkg`:

```{literalinclude} /sources/http-server/cmd/main/moon.pkg
:language: moonbit
:caption: cmd/main/moon.pkg
```

Replace `cmd/main/main.mbt` to bind `127.0.0.1:8080` and route requests to `@api`:

```{literalinclude} /sources/http-server/cmd/main/main.mbt
:language: moonbit
:caption: cmd/main/main.mbt
```

Key details in `cmd/main/main.mbt`:

- Declaring `async fn main` starts the native async runtime automatically.
- `catch` handles bind failures on startup and falls back to `""` if reading a request body fails.
- `match (request.meth, request.path)` dispatches each route to the library.
- `send_api_response` writes the status, reason phrase, headers, and JSON body.

## Step 6: Run and Test Live Endpoints

Start the server from the module root:

```bash
moon run cmd/main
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

## Next Steps

- Compile a MoonBit library to `.wasm` in [Compile to WebAssembly (WasmGC)](./wasm-quickstart.md).
- Share one validation package across `js` and `native` targets in [Fullstack in One Module](./fullstack-one-project.md).
- Read the [Async Reference](https://docs.moonbitlang.com/en/latest/language/async-experimental.html) and [Moon CLI Commands Reference](https://docs.moonbitlang.com/en/latest/toolchain/moon/commands.html).
