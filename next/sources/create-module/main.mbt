///|
fn main {
  let result = try {
    let greeting = @greet.greet_many("MoonBit", "2")
    let summary = @greet.build_summary(greeting)
    "\{summary.text} (x\{summary.count})"
  } catch {
    @greet.GreetingError::EmptyName => "error: name is empty"
    @greet.GreetingError::InvalidRepeat(raw) => "error: bad repeat \{raw}"
  }
  println(result)
}
