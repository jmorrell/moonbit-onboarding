///|
test "greet formats a name" {
  let message = @greeter.greet("  Ada  ")
  inspect(message, content="HELLO, ADA!")
}

///|
test "greet_many builds a greeting and summary" {
  let greeting = @greeter.greet_many("Ada", "3")
  let expected : @greeter.Greeting = { message: "HELLO, ADA!", repeat: 3, }
  @test.assert_eq(greeting, expected)
  let summary = @greeter.build_summary(greeting)
  inspect(summary.text, content="[GREET] HELLO, ADA!")
  assert_eq(summary.count, 3)
}

///|
test "greet raises EmptyName on blank input" {
  let outcome = try {
    let _ = @greeter.greet("   ")
    "ok"
  } catch {
    @greeter.GreetingError::EmptyName => "empty"
    @greeter.GreetingError::InvalidRepeat(_) => "invalid"
  }
  assert_eq(outcome, "empty")
}
