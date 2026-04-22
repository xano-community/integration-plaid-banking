function "plaid_exchange_public_token" {
  description = "Exchange a Plaid public token for a permanent access token"
  input {
    text public_token { description = "Public token from Plaid Link onSuccess callback" }
  }
  stack {
    api.request {
      url = $env.PLAID_BASE_URL ~ "/item/public_token/exchange"
      method = "POST"
      headers = ["Content-Type: application/json"]
      params = {
        client_id: $env.PLAID_CLIENT_ID,
        secret: $env.PLAID_SECRET,
        public_token: $input.public_token
      }
      mock = {
        "exchanges token successfully": { response: { status: 200, result: { access_token: "access-sandbox-de3ce8ef-33f8-452c-a685-8671031fc0f6", item_id: "M5eVJqLnv3tbzdq9LDRluXVb0pZVImbLg", request_id: "Aim3b" } } }
      }
    } as $api_result

    precondition ($api_result.response.status == 200) {
      error_type = "standard"
      error = "Plaid API error: " ~ $api_result.response.result
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "exchanges token successfully" {
    input = { public_token: "public-sandbox-5c224a01-8314-4491-a06f-39e193d5cddc" }
    expect.to_not_be_null ($response.access_token)
    expect.to_not_be_null ($response.item_id)
  }
}