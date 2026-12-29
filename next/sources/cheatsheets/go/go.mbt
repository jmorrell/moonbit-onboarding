///|
pub(all) struct ServerConfig {
  host : String
  port : Int32
}

///|
pub(all) enum Status {
  Running(Int32)
  Stopped
}

///|
pub fn status_text(status : Status) -> String {
  match status {
    Running(pid) => "running (pid \{pid})"
    Stopped => "stopped"
  }
}

///|
pub(all) suberror ConfigError {
  InvalidPort(Int32)
}

///|
pub fn validate_port(port : Int32) -> Int32 raise ConfigError {
  if port <= 0 || port > 65535 {
    raise InvalidPort(port)
  }
  port
}

///|
pub fn safe_port(port : Int32) -> Int32 {
  validate_port(port) catch {
    InvalidPort(_) => 8080
  }
}

///|
pub(open) trait Describable {
  fn describe(Self) -> String
}

///|
pub impl Describable for ServerConfig with fn describe(self) {
  "\{self.host}:\{self.port}"
}

///|
pub fn[T : Describable] print_summary(item : T) -> String {
  "service=" + item.describe()
}

///|
fn internal_default_host() -> String {
  "127.0.0.1"
}

///|
pub fn default_config() -> ServerConfig {
  { host: internal_default_host(), port: 8080, }
}
