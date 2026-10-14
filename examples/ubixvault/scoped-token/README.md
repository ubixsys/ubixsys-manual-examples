# uBixVault scoped token: read-only access

Manual section: uBixVault manual, Policies and tokens (placeholder, confirm the title).
Based on uBixVault v1.5.0.

**Needs a running service:** an initialised, unsealed uBixVault and its root token
(the quickstart example prints one).

```sh
VAULT_TOKEN=<root token> UBIXVAULT_ADDR=http://127.0.0.1:8200 sh run.sh
```

Prerequisites: `curl` and `jq`.

## Expected output

```text
== seed secret/data/app
== write policy app-ro
== create a token with policy app-ro
== read with the scoped token (expect 200)
200
== write with the scoped token (expect 403)
403
```

The policy write prints the server's response body between the headings (empty
or a short JSON object). Not run against a live server when this was written.
