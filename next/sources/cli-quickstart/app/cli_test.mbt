///|
test "parse config for stdout" {
  let config = @app.parse_config(["https://www.moonbitlang.com/llms.txt"])
  assert_eq(config.url, "https://www.moonbitlang.com/llms.txt")
  @test.assert_eq(config.output, None)
}

///|
test "parse config for file output" {
  let config = @app.parse_config([
    "https://www.moonbitlang.com/llms.txt", "-o", "llms.txt",
  ])
  assert_eq(config.url, "https://www.moonbitlang.com/llms.txt")
  guard config.output is Some(path) else { fail("expected an output path") }
  assert_eq(path, "llms.txt")
}
