///|
pub(all) struct User {
  id : Int32
  name : String
}

///|
pub(all) enum ApiState {
  Loading
  Ready(User)
  Failed(String)
}

///|
pub fn describe_state(state : ApiState) -> String {
  match state {
    Loading => "loading"
    Ready(user) => "user: \{user.name}"
    Failed(msg) => "error: \{msg}"
  }
}

///|
pub fn find_user(users : Array[User], id : Int32) -> User? {
  for user in users {
    if user.id == id {
      return Some(user)
    }
  }
  None
}

///|
pub fn user_label(user : User?) -> String {
  match user {
    Some(u) => u.name
    None => "anonymous"
  }
}

///|
pub(all) suberror ParseError {
  EmptyInput
}

///|
pub fn parse_port(raw : String) -> Int32 raise ParseError {
  if raw.length() == 0 {
    raise EmptyInput
  }
  8080
}

///|
pub fn safe_port(raw : String) -> Int32 {
  parse_port(raw) catch {
    EmptyInput => 3000
  }
}

///|
fn double(n : Int32) -> Int32 {
  n * 2
}

///|
fn add_one(n : Int32) -> Int32 {
  n + 1
}

///|
pub fn pipeline_demo(n : Int32) -> Int32 {
  n |> double |> add_one
}
