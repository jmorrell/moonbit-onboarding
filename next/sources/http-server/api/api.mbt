///|
#derive(Eq, ToJson, FromJson)
pub(all) struct Item {
  id : Int32
  name : String
}

///|
pub extend Item with Eq::{not_equal, equal}

///|
pub extend Item with ToJson::{to_json}

///|
pub extend Item with @moonbitlang/core/json.FromJson::{from_json}

///|
#derive(FromJson)
pub(all) struct CreateItemRequest {
  name : String
}

///|
pub extend CreateItemRequest with @moonbitlang/core/json.FromJson::{from_json}

///|
pub(all) struct ApiResponse {
  status : Int32
  reason : String
  body : String
}

///|
pub struct ItemStore {
  items : Array[Item]
  mut next_id : Int32
}

///|
pub fn ItemStore::new() -> ItemStore {
  { items: [], next_id: 1, }
}

///|
pub fn ItemStore::list(self : ItemStore) -> Array[Item] {
  self.items.copy()
}

///|
pub fn ItemStore::add_item(self : ItemStore, name : String) -> Item {
  let item = { id: self.next_id, name, }
  self.next_id += 1
  self.items.push(item)
  item
}

///|
fn json_response(status : Int32, reason : String, value : Json) -> ApiResponse {
  { status, reason, body: value.stringify(), }
}

///|
pub fn health_response() -> ApiResponse {
  json_response(200, "OK", { "status": "ok" })
}

///|
pub fn ItemStore::list_items(self : ItemStore) -> ApiResponse {
  json_response(200, "OK", ToJson::to_json(self.items))
}

///|
pub fn ItemStore::create_item(
  self : ItemStore,
  raw_body : String,
) -> ApiResponse {
  let request : CreateItemRequest = @json.from_json(@json.parse(raw_body)) catch {
    _ => return json_response(400, "Bad Request", { "error": "invalid json" })
  }
  let name = request.name.trim().to_owned()
  if name.length() == 0 {
    return json_response(400, "Bad Request", { "error": "name is required" })
  }
  let item = self.add_item(name)
  json_response(201, "Created", item.to_json())
}

///|
pub fn not_found_response() -> ApiResponse {
  json_response(404, "Not Found", { "error": "not found" })
}
