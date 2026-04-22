function "plaid_get_accounts" {
  description = "Get accounts associated with a Plaid access token"
  input {
    text access_token { description = "Plaid access token from token exchange" }
    json account_ids? { description = "Array of specific account IDs to retrieve" }
  }
  stack {
    var $params {
      value = {
        client_id: $env.PLAID_CLIENT_ID,
        secret: $env.PLAID_SECRET,
        access_token: $input.access_token
      }
    }

    conditional {
      if ($input.account_ids != null) {
        var.update $params { value = $params|set:"options":{ account_ids: $input.account_ids } }
      }
    }

    api.request {
      url = $env.PLAID_BASE_URL ~ "/accounts/get"
      method = "POST"
      headers = ["Content-Type: application/json"]
      params = $params
      mock = {
        "retrieves accounts successfully": { response: { status: 200, result: { accounts: [{ account_id: "BxBXxLj1m4HMXBm9WZZmCWVbPjX16EHwv99vp", name: "Plaid Checking", type: "depository", subtype: "checking", balances: { available: 100.0, current: 110.0, iso_currency_code: "USD" } }], item: { item_id: "M5eVJqLnv3tbzdq9LDRluXVb0pZVImbLg" }, request_id: "Aim3b" } } }
      }
    } as $api_result

    precondition ($api_result.response.status == 200) {
      error_type = "standard"
      error = "Plaid API error: " ~ $api_result.response.result
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "retrieves accounts successfully" {
    input = { access_token: "access-sandbox-de3ce8ef-33f8-452c-a685-8671031fc0f6" }
    expect.to_not_be_null ($response.accounts)
    expect.to_not_be_null ($response.item)
  }
}