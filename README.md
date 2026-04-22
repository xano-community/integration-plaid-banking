# Plaid Integration for Xano

Connect to users' bank accounts through Plaid. Initialize the Plaid Link flow, exchange tokens for persistent access, and retrieve account information.

This integration also provisions 1 database table (see `tables/`).

## Functions

| Function | Description |
| --- | --- |
| `plaid_create_link_token` | Creates a Link token to initialize Plaid Link in your client app. |
| `plaid_exchange_public_token` | Exchanges a public token from Plaid Link for a persistent access token. |
| `plaid_get_accounts` | Retrieves bank accounts associated with an access token. |

## Install

### Option A — Ask Claude Code

With the [Xano MCP](https://github.com/xano-labs/mcp-server) enabled in Claude Code, paste this into Claude:

> Install the integration at https://github.com/xano-community/integration-plaid-banking into my Xano workspace.

Claude will clone the repo and push the functions and tables to your workspace.

### Option B — Use the Xano CLI

1. Install and authenticate the [Xano CLI](https://docs.xano.com/cli):
   ```sh
   npm install -g @xano/cli
   xano auth
   ```

2. Clone and push this integration:
   ```sh
   git clone https://github.com/xano-community/integration-plaid-banking.git
   cd integration-plaid-banking
   xano workspace:push . -w <your-workspace-id>
   ```

   Replace `<your-workspace-id>` with the ID from `xano workspace:list`.

## Configure Credentials

1. Sign up or log in at https://dashboard.plaid.com.
2. Navigate to Team Settings > Keys and copy your Client ID and Secret.
3. Note the environment base URL: https://sandbox.plaid.com (Sandbox), https://development.plaid.com (Development), or https://production.plaid.com (Production).
4. In your Xano workspace, go to Settings > Environment Variables and add PLAID_CLIENT_ID, PLAID_SECRET, and PLAID_BASE_URL with the appropriate values.

Environment variables used by this integration:

- `PLAID_BASE_URL`
- `PLAID_CLIENT_ID`
- `PLAID_SECRET`

See `.env.example` for a template.

## Usage

Call any function from another function, task, or API endpoint using `function.run`:

```xs
function.run "plaid_create_link_token" {
  input = {
    // See function signature for required parameters
  }
} as $result
```

## Function Reference

### `plaid_create_link_token`

Generates a short-lived Link token that your frontend uses to open the Plaid Link modal. Requires a client user ID and the desired products (e.g., transactions, auth). The token configures which institutions and account types users can connect.

### `plaid_exchange_public_token`

After a user completes the Plaid Link flow, your client receives a temporary public token. This function exchanges it for a permanent access token and item ID. Store the access token securely to make ongoing data requests for that user's linked accounts.

### `plaid_get_accounts`

Returns a list of financial accounts linked to a given access token, including account names, types, subtypes, and current balances. Use this to display connected accounts to users or to determine which account to pull transactions from.

## License

MIT — see [LICENSE](./LICENSE).
