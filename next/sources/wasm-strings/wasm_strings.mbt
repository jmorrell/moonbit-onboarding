///|
#export_name("greet")
pub fn greet(name : String) -> String {
  let clean = name.trim().to_owned()
  if clean == "" {
    "Hello, stranger!"
  } else {
    "Hello, \{clean}!"
  }
}

///|
#export_name("normalize_tag")
pub fn normalize_tag(raw : String) -> String {
  let clean = raw.trim().to_lower().to_owned()
  clean.replace_all(old=" ", new="-")
}
