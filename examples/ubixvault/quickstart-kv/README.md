# uBixVault quickstart: initialise, unseal, KV v2

Manual section: uBixVault manual, Quickstart (placeholder, confirm the title).
Based on uBixVault v1.5.0.

**Needs a running service:** an uninitialised uBixVault server, started in dev mode
(plain HTTP, see the uBixVault README).

```sh
./bin/ubixvault server -data ./data -audit-log ./audit.log   # in another terminal
UBIXVAULT_ADDR=http://127.0.0.1:8200 sh run.sh
```

Prerequisites: `curl` and `jq`.

## Expected output

Shape of the output from the uBixVault v1.5.0 README; values differ per run, and
this example was not run against a live server when it was written.

```text
== initialize (3 shares, threshold 2)
== unseal with two shares
{... "sealed":false ...}
== write secret/data/app
{... version 1 metadata ...}
== read secret/data/app
{... "data":{"data":{"api_key":"sk-123"}, ...}}
== root token (export it for the other examples)
export VAULT_TOKEN=uv....
```

Running it twice against the same server fails at the first step: the vault is
already initialised.
