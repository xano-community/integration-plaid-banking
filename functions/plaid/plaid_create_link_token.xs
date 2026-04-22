function "plaid_create_link_token" {
  description = "Create a Plaid Link token for initializing Plaid Link"
  input {
    text client_user_id { description = "Your system's unique user ID" }
    text client_name { description = "App name shown in Link UI (max 30 chars)" }
    text language?="en" { description = "Language code (en, es, fr, etc.)" }
    json products? { description = "Array of Plaid product strings (e.g. ['auth', 'transactions'])" }
    json country_codes? { description = "Array of ISO 3166-1 alpha-2 country codes" }
    text webhook? { description = "URL for webhook notifications" }
  }
  stack {
    var $products { value = $input.products ?? ["auth"] }
    var $country_codes { value = $input.country_codes ?? ["US"] }

    var $params {
      value = {
        client_id: $env.PLAID_CLIENT_ID,
        secret: $env.PLAID_SECRET,
        client_name: $input.client_name,
        language: $input.language,
        country_codes: $country_codes,
        user: {
          client_user_id: $input.client_user_id
        },
        products: $products
      }
    }
    var.update $params { value = $params|set_ifnotnull:"webhook":$input.webhook }

    api.request {
      url = $env.PLAID_BASE_URL ~ "/link/token/create"
      method = "POST"
      headers = ["Content-Type: application/json"]
      params = $params
      mock = {
        "creates link token successfully": { response: { status: 200, result: { link_token: "link-sandbox-af1a0311-da53-4636-b754-dd15c7a2", expiration: "2024-01-16T10:30:00Z", request_id: "Aim3b" } } }
      }
    } as $api_result

    precondition ($api_result.response.status == 200) {
      error_type = "standard"
      error = "Plaid API error: " ~ $api_result.response.result
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "creates link token successfully" {
    input = { client_user_id: "user_123", client_name: "MyApp" }
    expect.to_not_be_null ($response.link_token)
    expect.to_not_be_null ($response.expiration)
  }
}