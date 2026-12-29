///|
test "direct string helpers" {
  inspect(
    @wasm_strings.greet("  MoonBit 🚀  "),
    content="Hello, MoonBit 🚀!",
  )
  inspect(@wasm_strings.greet("   "), content="Hello, stranger!")
  inspect(
    @wasm_strings.normalize_tag("  Wasm GC Strings "),
    content="wasm-gc-strings",
  )
}
