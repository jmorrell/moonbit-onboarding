///|
pub(all) struct Point {
  x : Int32
  y : Int32
}

///|
pub struct Token {
  value : String
}

///|
pub fn issue_token(value : String) -> Token {
  { value, }
}

///|
pub(all) enum Shape {
  Circle(Double)
  Rect(Double, Double)
}

///|
pub fn area(shape : Shape) -> Double {
  match shape {
    Circle(r) => 3.14 * r * r
    Rect(w, h) => w * h
  }
}

///|
pub fn[T : Show] format_pair(a : T, b : T) -> String {
  "(\{a}, \{b})"
}

///|
pub trait SealedLabel {
  fn label(Self) -> String
}

///|
pub(open) trait Renderable {
  fn render(Self) -> String
}

///|
pub impl SealedLabel for Point with fn label(self) {
  "(\{self.x}, \{self.y})"
}

///|
pub impl Renderable for Point with fn render(self) {
  "point(\{self.x}, \{self.y})"
}

///|
pub(all) suberror MathError {
  DivByZero
}

///|
pub fn divide(a : Int32, b : Int32) -> Int32 raise MathError {
  if b == 0 {
    raise DivByZero
  }
  a / b
}

///|
pub fn divide_or_zero(a : Int32, b : Int32) -> Int32 {
  divide(a, b) catch {
    DivByZero => 0
  }
}
