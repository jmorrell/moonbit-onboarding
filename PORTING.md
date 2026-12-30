# Porting Into `moonbitlang/moonbit-docs`

This repository uses the Sphinx, MyST, `_ext/`, `next/tutorial/`, and `next/sources/` layout from [`moonbitlang/moonbit-docs`](https://github.com/moonbitlang/moonbit-docs).
Copy the Markdown and source files directly without converting their format.

## 1. File Mapping (1:1 Drop-In)

Copy the tutorial pages and backing source projects directly:

| Source (`moonbit-onboarding`) | Destination (`moonbitlang/moonbit-docs`) | Action |
| --- | --- | --- |
| `next/tutorial/quickstart.md` | `next/tutorial/quickstart.md` | Add new page |
| `next/tutorial/create-module.md` | `next/tutorial/create-module.md` | Add new page |
| `next/tutorial/using-agents.md` | `next/tutorial/using-agents.md` | Add new page |
| `next/tutorial/build-a-cli.md` | `next/tutorial/build-a-cli.md` | Replaces `next/tutorial/cli-quickstart.md`; redirect old slug if desired |
| `next/tutorial/http-server.md` | `next/tutorial/http-server.md` | Add new page |
| `next/tutorial/compile-to-wasm.md` | `next/tutorial/compile-to-wasm.md` | Replaces `next/tutorial/wasm-quickstart.md` (add new page or redirect old slug if desired) |
| `next/tutorial/wasm-vs-wasm-gc.md` | `next/tutorial/wasm-vs-wasm-gc.md` | Add new page |
| `next/tutorial/fullstack-project.md` | `next/tutorial/fullstack-project.md` | Replaces `next/tutorial/fullstack-one-project.md`; redirect old slug if desired |
| `next/tutorial/for-typescript-programmers.md` | `next/tutorial/for-typescript-programmers.md` | Add new page |
| `next/tutorial/for-rust-programmers.md` | `next/tutorial/for-rust-programmers.md` | Add new page |
| `next/tutorial/for-go-programmers.md` | `next/tutorial/for-go-programmers.md` | Replace or link alongside `next/tutorial/for-go-programmers/` |
| `next/sources/quickstart/` | `next/sources/quickstart/` | Add new source project |
| `next/sources/create-module/` | `next/sources/create-module/` | Add new source project |
| `next/sources/cli-quickstart/` | `next/sources/cli-quickstart/` | Replace existing source project |
| `next/sources/http-server/` | `next/sources/http-server/` | Add new source project |
| `next/sources/wasm-quickstart/` | `next/sources/wasm-quickstart/` | Add new source project |
| `next/sources/wasm-strings/` | `next/sources/wasm-strings/` | Add new source project |
| `next/sources/fullstack-one-project/` | `next/sources/fullstack-one-project/` | Replace existing source project |
| `next/sources/cheatsheets/` | `next/sources/cheatsheets/` | Optional: keep in CI to verify cheatsheet snippets |

Do **not** overwrite `moonbitlang/moonbit-docs/next/conf.py` or `next/index.md` wholesale; instead merge only the `toctree` entries listed below.

## 2. Convert External Reference Links to Internal Paths

In this standalone prototype, links to the official Language Reference and Toolchain Reference use absolute `https://docs.moonbitlang.com/en/latest/...` URLs so there are zero broken internal links.
When porting into `moonbitlang/moonbit-docs`, replace those URLs with root-relative `.md` paths:

| Standalone URL | In-tree `moonbit-docs` path |
| --- | --- |
| `https://docs.moonbitlang.com/en/latest/language/index.html` | `/language/index.md` |
| `https://docs.moonbitlang.com/en/latest/language/packages.html` | `/language/packages.md` |
| `https://docs.moonbitlang.com/en/latest/language/error-handling.html` | `/language/error-handling.md` |
| `https://docs.moonbitlang.com/en/latest/language/tests.html` | `/language/tests.md` |
| `https://docs.moonbitlang.com/en/latest/language/ffi.html` | `/language/ffi.md` |
| `https://docs.moonbitlang.com/en/latest/language/async-experimental.html` | `/language/async-experimental.md` |
| `https://docs.moonbitlang.com/en/latest/toolchain/index.html` | `/toolchain/index.md` |
| `https://docs.moonbitlang.com/en/latest/toolchain/moon/module.html` | `/toolchain/moon/module.md` |
| `https://docs.moonbitlang.com/en/latest/toolchain/moon/package.html` | `/toolchain/moon/package.md` |
| `https://docs.moonbitlang.com/en/latest/toolchain/moon/package.html#link-options` | `/toolchain/moon/package.md#link-options` |
| `https://docs.moonbitlang.com/en/latest/toolchain/moon/package.html#supported-targets` | `/toolchain/moon/package.md#supported-targets` |
| `https://docs.moonbitlang.com/en/latest/toolchain/moon/commands.html` | `/toolchain/moon/commands.md` |

Verify zero remaining hardcoded `docs.moonbitlang.com` links inside `next/tutorial/`:

```bash
grep -rn "docs.moonbitlang.com/en/latest" next/tutorial/
```

## 3. Update `toctree` in `moonbit-docs/next/tutorial/index.md`

Add the new pages to the `{toctree}` block in `next/tutorial/index.md`:

```markdown
```{toctree}
:hidden:
quickstart
create-module
using-agents
build-a-cli
http-server
compile-to-wasm
wasm-vs-wasm-gc
fullstack-project
for-typescript-programmers
for-rust-programmers
for-go-programmers
tour
```
```

Update the landing links in `next/tutorial/index.md` (and `next/index.md` if desired) so newcomers start with `quickstart.md`, `create-module.md`, and `using-agents.md`.

## 4. Register Source Checks and Refresh i18n

1. Add `next/sources/quickstart`, `next/sources/create-module`, `next/sources/http-server`, `next/sources/wasm-quickstart`, `next/sources/wasm-strings`, and (optionally) `next/sources/cheatsheets` to `moonbit-docs`'s `justfile` / CI source-check targets.
2. Refresh gettext translation catalogs (`locales/`) from the `moonbit-docs` root:

```bash
just i18n
```

3. Build the HTML docs and check for warnings:

```bash
cd next && uv run --with-requirements requirements.txt make html SPHINXOPTS="-W --keep-going"
```
