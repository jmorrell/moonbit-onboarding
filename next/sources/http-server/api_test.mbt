///|
test "create and list items" {
  let store = @http_server.ItemStore::new()
  let created = store.create_item("{\"name\":\"  Write docs  \"}")
  assert_eq(created.status, 201)
  assert_eq(created.reason, "Created")
  assert_eq(created.body, "{\"id\":1,\"name\":\"Write docs\"}")

  let listed = store.list_items()
  assert_eq(listed.status, 200)
  assert_eq(listed.body, "[{\"id\":1,\"name\":\"Write docs\"}]")
  assert_eq(store.list().length(), 1)
}

///|
test "reject blank item name" {
  let store = @http_server.ItemStore::new()
  let res = store.create_item("{\"name\":\"   \"}")
  assert_eq(res.status, 400)
  assert_eq(res.body, "{\"error\":\"name is required\"}")
  assert_eq(store.list().length(), 0)
}

///|
test "reject malformed json" {
  let store = @http_server.ItemStore::new()
  let res = store.create_item("{\"name\":")
  assert_eq(res.status, 400)
  assert_eq(res.body, "{\"error\":\"invalid json\"}")
  assert_eq(store.list().length(), 0)
}

///|
test "health and not found responses" {
  let health = @http_server.health_response()
  assert_eq(health.status, 200)
  assert_eq(health.body, "{\"status\":\"ok\"}")

  let missing = @http_server.not_found_response()
  assert_eq(missing.status, 404)
  assert_eq(missing.body, "{\"error\":\"not found\"}")
}
