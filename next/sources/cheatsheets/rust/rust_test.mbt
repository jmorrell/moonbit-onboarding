///|
struct CustomTag {
  text : String
}

///|
impl @rust.Renderable for CustomTag with fn render(self) {
  self.text
}

///|
test "rust cheatsheet snippets" {
  let p : @rust.Point = { x: 3, y: 4, }
  let tok = @rust.issue_token("abc")
  inspect(tok.value, content="abc")
  inspect(@rust.area(Rect(3.0, 4.0)), content="12")
  inspect(@rust.format_pair(1, 2), content="(1, 2)")
  inspect(@rust.SealedLabel::label(p), content="(3, 4)")
  let tag : CustomTag = { text: "ok", }
  inspect(@rust.Renderable::render(tag), content="ok")
  inspect(@rust.divide_or_zero(10, 2), content="5")
  inspect(@rust.divide_or_zero(10, 0), content="0")
}
