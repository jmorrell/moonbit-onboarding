///|
test "greet formats a name" {
  let message = @greet.greet("  Ada  ")
  inspect(message, content="HELLO, ADA!")
}

///|
test "greet_many builds a greeting and summary" {
  let greeting = @greet.greet_many("Ada", "3")
  let expected : @greet.Greeting = { message: "HELLO, ADA!", repeat: 3, }
  @test.assert_eq(greeting, expected)
  let summary = @greet.build_summary(greeting)
  inspect(summary.text, content="[GREET] HELLO, ADA!")
  assert_eq(summary.count, 3)
}

///|
test "greet raises EmptyName on blank input" {
  let outcome = try {
    let _ = @greet.greet("   ")
    "ok"
  } catch {
    @greet.GreetingError::EmptyName => "empty"
    @greet.GreetingError::InvalidRepeat(_) => "invalid"
  }
  assert_eq(outcome, "empty")
}
