///|
let json_headers : Map[@http.CaseInsensitiveString, String] = {
  "Content-Type": "application/json; charset=utf-8",
}

///|
async fn send_api_response(
  conn : @http.ServerConnection,
  res : @api.ApiResponse,
) -> Unit {
  conn.send_response(res.status, res.reason, extra_headers=json_headers)
  conn.text.write(res.body)
  conn.end_response()
}

///|
async fn main {
  let store = @api.ItemStore::new()
  let addr = "127.0.0.1:8080"
  let server = @http.Server(@socket.Addr::parse(addr)) catch {
    err => {
      @stdio.stdout.text.write("failed to start server: \{err}\n")
      return
    }
  }
  @stdio.stdout.text.write("listening on http://\{addr}\n")
  server.run_forever((request, conn) => {
    let response = match (request.meth, request.path) {
      (Get, "/health") => @api.health_response()
      (Get, "/items") => store.list_items()
      (Post, "/items") => {
        let body = conn.text.read_all() catch { _ => "" }
        store.create_item(body)
      }
      _ => @api.not_found_response()
    }
    send_api_response(conn, response)
  })
}
