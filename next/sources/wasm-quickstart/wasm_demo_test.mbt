///|
test "exported math helpers" {
  inspect(@wasm_demo.add(20, 22), content="42")
  inspect(@wasm_demo.fib(10), content="55")
  inspect(@wasm_demo.clamp_score(120, 0, 100), content="100")
  inspect(@wasm_demo.clamp_score(-5, 0, 100), content="0")
}
