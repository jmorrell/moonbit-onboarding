///|
using @fmt {shout}

///|
#derive(Eq, Debug)
pub(all) suberror GreetingError {
  EmptyName
  InvalidRepeat(String)
}

///|
pub extend GreetingError with Eq::{equal, not_equal}

///|
#derive(Eq, Debug)
pub(all) struct Greeting {
  message : String
  repeat : Int32
}

///|
pub extend Greeting with Eq::{equal, not_equal}

///|
pub struct Summary {
  text : String
  count : Int32
}

///|
fn clean_name(raw : String) -> String {
  raw.trim().to_owned()
}

///|
pub fn greet(name : String) -> String raise GreetingError {
  let clean = clean_name(name)
  if clean.length() == 0 {
    raise EmptyName
  }
  shout("Hello, \{clean}")
}

///|
pub fn greet_many(
  name : String,
  count_text : String,
) -> Greeting raise GreetingError {
  let message = greet(name)
  let repeat = @string.parse_int(count_text) catch {
    _ => raise InvalidRepeat(count_text)
  }
  if repeat <= 0 {
    raise InvalidRepeat(count_text)
  }
  { message, repeat, }
}

///|
pub fn build_summary(greeting : Greeting) -> Summary {
  let text = @fmt.badge("GREET", greeting.message)
  { text, count: greeting.repeat, }
}
