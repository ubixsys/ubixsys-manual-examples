# uBixCore: store passwords with a pepper from uBixVault

Manual section: Guides, "Store passwords in a uBixCore app".
Based on uBixCore v0.47.0 and uBixVault v1.9.0.

**Needs:** PHP 8.5+ built with Argon2 (`password_algos()` lists `argon2id`), and
for the full run an unsealed uBixVault.

| File | What it is |
| --- | --- |
| [`php/App/Service/PasswordService.php`](php/App/Service/PasswordService.php) | hash, verify and needs-rehash: HMAC-SHA256 with the pepper, then Argon2id |
| [`tests/Service/PasswordServiceTest.php`](tests/Service/PasswordServiceTest.php) | the standards test plus behaviour: verifies, salts, refuses a short pepper |
| [`app/HelloApi/src/Dependencies.php`](app/HelloApi/src/Dependencies.php) | the skeleton's container with one added line wiring `AUTH_PEPPER` in |

The pepper is one secret for the whole app, kept in uBixVault and never in the
database. uBixCore copies it into the environment at boot when
`VAULT_APP_KV_PATH` points at it:

```sh
# store it once (KV v2, mounted at secret/)
curl -s -H "X-Vault-Token: $VAULT_TOKEN" -X POST $VAULT_ADDR/v1/secret/data/acme/auth \
  -d "{\"data\":{\"AUTH_PEPPER\":\"$(openssl rand -base64 48)\"}}"

# the app's environment
VAULT_ADDR=...  VAULT_K8S_ROLE=... (or VAULT_TOKEN for local runs)
VAULT_APP_KV_PATH=acme/auth  VAULT_DB_STRATEGY=none   # none: this app has no database yet
```

## Expected output

`php bin/ubix code:review` in a skeleton project with these files:

```text
✔ phpcs
✔ phpstan
✔ phpunit 7 tests, 228 assertions
0 violations found
```

Booting with `Ubix\Bootstrap\environment()` against uBixVault v1.9.0 with the
variables above, the container's `PasswordService` produced a
`$argon2id$v=19$m=65536,t=4,p=1$...` hash that verified with the right password
and not with a wrong one. Without the vault, `AUTH_PEPPER` is empty and the
service refuses to start, so passwords are never hashed without the pepper.

Run on 2026-12-17 with PHP 8.5.4: this is the real output.
