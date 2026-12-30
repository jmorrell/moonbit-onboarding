#!/usr/bin/env bash
set -euo pipefail

export PATH="$HOME/.moon/bin:/opt/homebrew/bin:$PATH"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SOURCES="$ROOT/next/sources"

echo "=== Toolchain ==="
moon version --all
node -v

echo ""
echo "=== 0. quickstart (minimal 3-file executable) ==="
(
  cd "$SOURCES/quickstart"
  moon check --deny-warn
  moon fmt --check
  output="$(moon run .)"
  echo "quickstart output: $output"
  if [[ "$output" != "Hello, MoonBit!" ]]; then
    echo "Unexpected quickstart output: $output" >&2
    exit 1
  fi
)

echo ""
echo "=== 1. create-module (all targets) ==="
(
  cd "$SOURCES/create-module"
  moon check --deny-warn --target all
  moon test --deny-warn --target all
  output="$(moon run .)"
  echo "create-module output: $output"
  if [[ "$output" != "[GREET] HELLO, MOONBIT! (x2)" ]]; then
    echo "Unexpected create-module output: $output" >&2
    exit 1
  fi
)

echo ""
echo "=== 2. wasm-quickstart (wasm-gc + Node.js) ==="
(
  cd "$SOURCES/wasm-quickstart"
  moon check --deny-warn --target wasm-gc
  moon test --deny-warn --target wasm-gc
  moon build --target wasm-gc --release
  node_out="$(node run.mjs)"
  echo "$node_out"
  expected=$'add(20, 22) = 42\nfib(10) = 55\nclamp_score(120, 0, 100) = 100'
  if [[ "$node_out" != "$expected" ]]; then
    echo "Unexpected Node.js WasmGC output!" >&2
    exit 1
  fi
)

echo ""
echo "=== 2b. wasm-strings (wasm-gc JS string builtins + Node.js) ==="
(
  cd "$SOURCES/wasm-strings"
  moon check --deny-warn --target wasm-gc
  moon test --deny-warn --target wasm-gc
  moon build --target wasm-gc --release
  node_out="$(node run.mjs)"
  echo "$node_out"
  expected=$'Hello, MoonBit 🚀!\nHello, stranger!\nwasm-gc-strings'
  if [[ "$node_out" != "$expected" ]]; then
    echo "Unexpected Node.js WasmGC string output!" >&2
    exit 1
  fi
)

echo ""
echo "=== 3. cli-quickstart (native) ==="
(
  cd "$SOURCES/cli-quickstart"
  moon check --deny-warn --target native
  moon test --deny-warn --target native
  moon fmt --check
  moon build --target native
  bin="_build/native/debug/build/download_cli.exe"
  if [[ ! -x "$bin" ]]; then
    echo "Expected native binary at $bin" >&2
    exit 1
  fi
  help_out="$(moon run . -- --help)"
  echo "$help_out"
  if [[ "$help_out" != *"Usage: moon-fetch"* ]]; then
    echo "Unexpected cli-quickstart --help output!" >&2
    exit 1
  fi
)

echo ""
echo "=== 3b. http-server (native) ==="
(
  cd "$SOURCES/http-server"
  moon check --deny-warn --target native
  moon test --deny-warn --target native
  moon fmt --check
  moon build --target native
  bin="_build/native/debug/build/http_server.exe"
  if [[ ! -x "$bin" ]]; then
    echo "Expected native binary at $bin" >&2
    exit 1
  fi
  "$bin" >/dev/null 2>&1 &
  server_pid=$!
  trap 'kill "$server_pid" 2>/dev/null || true; wait "$server_pid" 2>/dev/null || true' EXIT
  health=""
  for _ in $(seq 1 25); do
    if health="$(curl -sf http://127.0.0.1:8080/health 2>/dev/null)"; then
      break
    fi
    sleep 0.1
  done
  echo "http-server /health: $health"
  if [[ "$health" != '{"status":"ok"}' ]]; then
    echo "Unexpected http-server /health output: $health" >&2
    exit 1
  fi
)

echo ""
echo "=== 4. fullstack-one-project (all targets) ==="
(
  cd "$SOURCES/fullstack-one-project"
  moon check --deny-warn --target all
  moon test --deny-warn --target all
)

echo ""
echo "=== 5. cheatsheets (all targets) ==="
(
  cd "$SOURCES/cheatsheets"
  moon check --deny-warn --target all
  moon test --deny-warn --target all
)

echo ""
echo "=== 6. Prose check ==="
python3 "$ROOT/scripts/check_prose.py"

echo ""
echo "=== 7. Sphinx HTML build (warnings as errors) ==="
(
  cd "$ROOT/next"
  uv run --with-requirements requirements.txt make clean
  uv run --with-requirements requirements.txt make html SPHINXOPTS="-W --keep-going"
)

echo ""
echo "All checks and builds succeeded."
