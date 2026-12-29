import fs from "node:fs";

const wasmBytes = fs.readFileSync(
  "_build/wasm-gc/release/build/wasm_demo.wasm",
);
const { instance } = await WebAssembly.instantiate(wasmBytes);
const { add, fib, clamp_score } = instance.exports;

console.log("add(20, 22) =", add(20, 22));
console.log("fib(10) =", fib(10));
console.log("clamp_score(120, 0, 100) =", clamp_score(120, 0, 100));
