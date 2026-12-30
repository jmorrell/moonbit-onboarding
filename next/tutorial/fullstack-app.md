# Build a Fullstack App

Build a fullstack app in one MoonBit module with one shared validation package and two target-specific executables:

- `shared/` defines the request types, error types, and validation rules for all targets.
- `frontend/` compiles to `js`, validates user input in the browser, and calls the backend.
- `backend/` compiles to `native`, serves the frontend bundle, and validates each JSON request again.

## Target Configuration Overview

This module uses `supported_targets` to keep target-specific packages separate:

- `moon.mod` declares `supported_targets = "+wasm+wasm-gc+js+native"` for the whole module.
- `shared/moon.pkg` omits `supported_targets`, so it compiles for every module target.
- `frontend/moon.pkg` sets `supported_targets = "js"` for the JavaScript target.
- `backend/moon.pkg` sets `supported_targets = "native"` for the native target.

Prefixing target names with `+` enables each target; a single name like `"js"` restricts a package to one target.
Both `frontend/` and `backend/` also declare `pkgtype(kind: "executable")`.

## Prerequisites

- Install the MoonBit toolchain (`moon`, `moonc`, and `moonrun`).
- Install a C compiler (such as `clang` or `gcc`) for the `native` target.
- Install `curl` (optional) to test API endpoints from the terminal.

## Step 1: Create the Module Layout

Create a new module directory and enter it:

```bash
moon new fullstack_project && cd fullstack_project
```

```{note}
As in the [5-Minute Quickstart](./quickstart.md), this guide assumes the minimal flat `moon new` layout (`.gitignore`, `AGENTS.md`, `moon.mod`, `moon.pkg`, and `main.mbt`).
```

Remove the starter `moon.pkg` and `main.mbt` so the root holds only `moon.mod`.
Then create the `shared/`, `frontend/`, and `backend/` package directories:

```bash
rm moon.pkg main.mbt
mkdir -p shared frontend backend
```

Replace `moon.mod` so the module `name` matches the `shared` package imports in `frontend/moon.pkg` and `backend/moon.pkg`:

```{code-block} moonbit
:caption: moon.mod
name = "username/fullstack_project"

version = "0.1.0"

preferred_target = "native"

supported_targets = "+wasm+wasm-gc+js+native"
```

## Step 2: Create the Shared Package

The `shared` package defines the JSON contract and validation rules once for both targets.

Create `shared/moon.pkg` to import the standard JSON package:

```{literalinclude} /sources/fullstack-one-project/shared/moon.pkg
:language: moonbit
:caption: shared/moon.pkg
```

Create `shared/task.mbt` to define the request, error, response, and validator:

```{literalinclude} /sources/fullstack-one-project/shared/task.mbt
:language: moonbit
:caption: shared/task.mbt
```

Key features in `shared/task.mbt`:

- `suberror` defines the typed error `TitleValidationError`, which functions `raise` and callers handle with `catch`.
- `#derive(Eq, ToJson, FromJson)` generates equality and JSON conversion implementations from each type definition.
- `pub extend` promotes derived trait implementations into dot-callable methods (such as `request.to_json()`) for importing packages.
- `request.title.trim().to_owned()` trims whitespace into a `StringView` and converts it back to a `String`.

Create `shared/shared_test.mbt` to verify validation rules, JSON encoding, and warning text:

```{literalinclude} /sources/fullstack-one-project/shared/shared_test.mbt
:language: moonbit
:caption: shared/shared_test.mbt
```

## Step 3: Create the Frontend Package (`js`)

The `frontend` package runs in the browser and compiles only for the `js` target.
It uses [Rabbita](https://moonbit-community.github.io/rabbita/), MoonBit's Elm-style browser UI framework, for state updates and HTTP requests.

Add Rabbita to `moon.mod` from the module root:

```bash
moon add moonbit-community/rabbita@0.16.4
```

This updates `moon.mod` with an `import` block:

```{literalinclude} /sources/fullstack-one-project/moon.mod
:language: moonbit
:caption: moon.mod
```

Create `frontend/moon.pkg`:

```{literalinclude} /sources/fullstack-one-project/frontend/moon.pkg
:language: moonbit
:caption: frontend/moon.pkg
```

The import `"moonbit-community/rabbita/http" @rhttp` assigns the custom alias `@rhttp` to avoid naming conflicts.

Create `frontend/main.mbt` to validate input locally, post JSON to `/submit`, and render the response:

```{literalinclude} /sources/fullstack-one-project/frontend/main.mbt
:language: moonbit
:caption: frontend/main.mbt
```

## Step 4: Create the Backend Package (`native`)

The `backend` package compiles only for the `native` target.
It serves the HTML page and compiled JavaScript bundle, and handles `POST /submit`.

Create `backend/moon.pkg`:

```{literalinclude} /sources/fullstack-one-project/backend/moon.pkg
:language: moonbit
:caption: backend/moon.pkg
```

`moonbitlang/core/async` ships with the standard library, so you do not need `moon add`.
Its API is marked experimental, so add `options("allow-experimental-packages": true)` to opt in.

Create `backend/index.html` to load the compiled frontend bundle:

```{literalinclude} /sources/fullstack-one-project/backend/index.html
:language: html
:caption: backend/index.html
```

Create `backend/main.mbt` to serve static files and validate incoming JSON requests:

```{literalinclude} /sources/fullstack-one-project/backend/main.mbt
:language: moonbit
:caption: backend/main.mbt
```

In `send_file`, `..` is the cascade operator: it chains multiple method calls on `conn`.

## Step 5: Build and Run the App

Build the frontend JavaScript bundle from the module root:

```bash
moon build frontend --target js
```

MoonBit writes the bundle to `_build/js/debug/build/frontend/frontend.js`.

Start the native backend server:

```bash
moon run backend --target native
```

The backend listens on `http://127.0.0.1:8080`.
Open `http://127.0.0.1:8080/` in your browser to test the form.
Leave the server running for the `curl` checks in the next step.

## Step 6: Test the API with `curl`

Open another terminal and run these `curl` commands:

```bash
curl -i http://127.0.0.1:8080/
curl -i http://127.0.0.1:8080/frontend.js
curl -i -X POST http://127.0.0.1:8080/submit \
  -H "Content-Type: application/json" \
  -d '{"title":"Write docs"}'
curl -i -X POST http://127.0.0.1:8080/submit \
  -H "Content-Type: application/json" \
  -d '{"title":"bad #title"}'
curl -i -X POST http://127.0.0.1:8080/submit \
  -H "Content-Type: application/json" \
  -d '{"title":'
```

Expected endpoint responses:

- `GET /` returns `200 OK` with HTML containing `<div id="app"></div>`.
- `GET /frontend.js` returns `200 OK` with the compiled JavaScript bundle.
- Valid `POST /submit` returns `200 OK` with `["Accepted","Write docs"]`.
- Invalid `POST /submit` returns `400 BadRequest` with `["ValidationError","ForbiddenHash"]`.
- Malformed JSON returns `400 BadRequest` with `"InvalidJson"`.

## Step 7: Verify All Targets

Run checks and tests across every supported target from the module root:

```bash
moon check --deny-warn --target all
moon test --deny-warn --target all
```

Your finished module layout looks like this:

```text
fullstack_project
├── .gitignore
├── AGENTS.md
├── backend
│   ├── index.html
│   ├── main.mbt
│   └── moon.pkg
├── frontend
│   ├── main.mbt
│   └── moon.pkg
├── moon.mod
└── shared
    ├── moon.pkg
    ├── shared_test.mbt
    └── task.mbt
```

## Next Steps

- Compile a MoonBit library to `.wasm` in [Compile to WebAssembly (WasmGC)](./compile-to-wasm.md).
- Read the [Supported Targets Reference](https://docs.moonbitlang.com/en/latest/toolchain/moon/package.html#supported-targets) and [Error Handling Reference](https://docs.moonbitlang.com/en/latest/language/error-handling.html).
- Compare MoonBit with your background in [MoonBit for TypeScript Developers](./for-typescript-programmers.md), [MoonBit for Rust Developers](./for-rust-programmers.md), or [MoonBit for Go Developers](./for-go-programmers.md).
