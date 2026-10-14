# uBixVault per-role token_max_ttl

Manual section: uBixVault manual, Authentication (placeholder, confirm the title).
Requires uBixVault v1.5.0 or later: `token_max_ttl` on every auth method was added
in 1.5.0.

**Needs a running service:** an initialised, unsealed uBixVault and its root token.

```sh
VAULT_TOKEN=<root token> UBIXVAULT_ADDR=http://127.0.0.1:8200 sh run.sh
```

`token_max_ttl` lowers the ceiling for tokens that user's logins receive: expiry and
renewal stop at login + `token_max_ttl`, never above the system maximum. A
`token_ttl` larger than `token_max_ttl` is refused with `400`.

## Expected output

```text
== create user alice: token_ttl 30m, token_max_ttl 1h (expect 204)
204
== read it back
{... "token_ttl":"30m0s","token_max_ttl":"1h0m0s" ...}
== token_ttl larger than token_max_ttl is refused (expect 400)
400
```

The read-back duration formatting is taken from the v1.5.0 source and was not
checked against a live server.
