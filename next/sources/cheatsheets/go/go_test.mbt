///|
test "black-box test checks public API" {
  let cfg : @go.ServerConfig = { host: "127.0.0.1", port: 8080, }
  inspect(@go.status_text(Running(42)), content="running (pid 42)")
  inspect(@go.safe_port(0), content="8080")
  inspect(@go.safe_port(9000), content="9000")
  inspect(@go.print_summary(cfg), content="service=127.0.0.1:8080")
}
