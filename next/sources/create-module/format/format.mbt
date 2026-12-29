///|
pub fn shout(text : String) -> String {
  text.to_upper() + "!"
}

///|
pub fn badge(tag : String, body : String) -> String {
  "[\{tag}] \{body}"
}
