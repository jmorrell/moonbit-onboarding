///|
#export_name("add")
pub fn add(a : Int32, b : Int32) -> Int32 {
  a + b
}

///|
#export_name("fib")
pub fn fib(n : Int32) -> Int32 {
  for i = 0, a = 0, b = 1; i < n; i = i + 1, a = b, b = a + b {

  } nobreak {
    a
  }
}

///|
#export_name("clamp_score")
pub fn clamp_score(score : Int32, min : Int32, max : Int32) -> Int32 {
  if score < min {
    min
  } else if score > max {
    max
  } else {
    score
  }
}
