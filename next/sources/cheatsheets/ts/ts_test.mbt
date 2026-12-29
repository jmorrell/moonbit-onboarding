///|
test "variables and mutability" {
  let host = "localhost"
  let mut retries = 3
  retries = retries + 1
  inspect("\{host}:\{retries}", content="localhost:4")
}

///|
test "struct enum option error pipeline" {
  let ada : @ts.User = { id: 1, name: "Ada", }
  inspect(@ts.describe_state(Ready(ada)), content="user: Ada")
  inspect(@ts.describe_state(Loading), content="loading")
  inspect(@ts.user_label(@ts.find_user([ada], 1)), content="Ada")
  inspect(@ts.user_label(@ts.find_user([ada], 2)), content="anonymous")
  inspect(@ts.safe_port(""), content="3000")
  inspect(@ts.safe_port("8080"), content="8080")
  inspect(@ts.pipeline_demo(5), content="11")
}
