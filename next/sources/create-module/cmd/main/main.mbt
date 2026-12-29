///|
fn main {
  let result = try {
    let greeting = @greeter.greet_many("MoonBit", "2")
    let summary = @greeter.build_summary(greeting)
    "\{summary.text} (x\{summary.count})"
  } catch {
    @greeter.GreetingError::EmptyName => "error: name is empty"
    @greeter.GreetingError::InvalidRepeat(raw) => "error: bad repeat \{raw}"
  }
  println(result)
}
