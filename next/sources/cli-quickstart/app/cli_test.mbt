///|
test "parse config for stdout" {
  let config = @app.parse_config(["https://example.com"])
  assert_eq(config.url, "https://example.com")
  @test.assert_eq(config.output, None)
}

///|
test "parse config for file output" {
  let config = @app.parse_config(["https://example.com", "-o", "example.html"])
  assert_eq(config.url, "https://example.com")
  guard config.output is Some(path) else { fail("expected an output path") }
  assert_eq(path, "example.html")
}
