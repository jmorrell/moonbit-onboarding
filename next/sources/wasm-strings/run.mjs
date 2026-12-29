import assert from "node:assert/strict";
import fs from "node:fs";

const wasmBytes = fs.readFileSync(
  "_build/wasm-gc/release/build/wasm_strings.wasm",
);
const { instance } = await WebAssembly.instantiate(
  wasmBytes,
  {},
  { builtins: ["js-string"], importedStringConstants: "_" },
);
const { greet, normalize_tag } = instance.exports;

const greeting = greet("  MoonBit 🚀  ");
const fallback = greet("   ");
const tag = normalize_tag("  Wasm GC Strings ");

assert.equal(greeting, "Hello, MoonBit 🚀!");
assert.equal(fallback, "Hello, stranger!");
assert.equal(tag, "wasm-gc-strings");

console.log(greeting);
console.log(fallback);
console.log(tag);
