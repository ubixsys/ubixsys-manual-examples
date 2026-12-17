# uBixVault: read a secret from your app

Manual section: Guides, "Hand a job one secret, and nothing else", step 6
("Read it from your app").
Based on uBixVault v1.9.0.

**Needs a running service:** an unsealed uBixVault with `secret/data/app` stored
and a token that can read it. The [`scoped-token`](../scoped-token) example
creates both.

The same read three ways. Each takes the vault's address and a token from the
environment, reads `secret/data/app`, and prints `api_key`.

| File | Language | Needs |
| --- | --- | --- |
| [`read.php`](read.php) | PHP 8.1+ | the `curl` and `json` extensions |
| [`read.py`](read.py) | Python 3.8+ | the standard library only |
| [`go/main.go`](go/main.go) | Go | HashiCorp's `github.com/hashicorp/vault/api`, unchanged |

```sh
export UBIXVAULT_ADDR=http://127.0.0.1:8200 VAULT_TOKEN=<scoped token>
php read.php
python3 read.py
(cd go && VAULT_ADDR=$UBIXVAULT_ADDR go run .)
```

## Expected output

Each prints:

```text
api_key from version 1: sk-123
```

With a token that may not read the path, the PHP and Python examples print
`uBixVault returned 403` and the Go example prints the client's
`permission denied` error; all three exit 1.

Run against uBixVault v1.9.0 on 2026-12-17 with PHP 8.5.4, Python 3 and
`github.com/hashicorp/vault/api` v1.23.0: this is the real output. CI does not
run these, because they need a service.
