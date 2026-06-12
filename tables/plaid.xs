table "plaid_data" {
  auth = false
  schema {
    int id
    int user_id {
      table = "user"
      description = "Reference to local user"
    }
    text access_token {
      description = "Plaid access token"
      sensitive = true
    }
    text item_id { description = "Plaid item ID" }
    text institution_name? { description = "Name of the linked financial institution" }
    timestamp created_at?=now
  }
  index = [
    {type: "primary", field: [{name: "id"}]}
    {type: "btree", field: [{name: "user_id"}]}
    {type: "btree|unique", field: [{name: "item_id"}]}
  ]
}
