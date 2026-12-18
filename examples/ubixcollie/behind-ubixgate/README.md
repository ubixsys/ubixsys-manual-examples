# uBixCollie behind uBixGate: each caller sees only their documents

Manual section: uBixCollie, Access keys (placeholder, confirm the title).
Requires uBixCollie v0.1.0-beta.4 and uBixGate v0.2.0-beta.1 or later
(`forward_groups` was added in uBixGate v0.1.0-beta.4).

**Needs a running service:** none for this script. It checks the gateway config and
runs uBixCollie's steps that need no database. Serving it needs PostgreSQL with
pgvector, an embedding endpoint, Vault and an OIDC identity provider.

```sh
sh run.sh
```

The collection gives the pay schedule the keys `hr` and `payroll` and every file in
`docs/support/` the key `support`; the leave policy has none, so every caller sees it.
uBixCollie decides nothing about who holds which key. The gateway does: it
authenticates the caller, and `forward_groups` sends the caller's groups that are on its
`only` list as `X-Ubixcollie-Access`. uBixCollie believes that header only from a caller
that also sends its shared secret, which is why the gateway's credential for this
upstream is the same value as uBixCollie's `UBIXCOLLIE_GATEWAY_TOKEN`.

To serve it, store the secret in Vault at `secret/data/mcp/collie` (field `token`),
then index and serve:

```sh
UBIXCOLLIE_COLLECTIONS=collections ubixcollie all handbook
UBIXCOLLIE_COLLECTIONS=collections UBIXCOLLIE_GATEWAY_TOKEN=<the secret> \
  ubixcollie serve handbook --http --host 0.0.0.0 --port 8000
ubixgate serve -config gateway.yaml
```

`ubixcollie all` and `serve` read `UBIXCOLLIE_DSN` and the `UBIXCOLLIE_EMBED_*`
settings from the environment; see uBixCollie's `docs/search.md`. Listening beyond
127.0.0.1 is safe here only because the server refuses any caller without the secret;
keep it on a network only the gateway can reach. A caller in `support`
then finds the escalation guide and the leave policy, and never the pay schedule.

## Expected output

Taken from a real run of uBixGate v0.2.0-beta.1 and uBixCollie v0.1.0-beta.4.

```text
== the gateway config is valid
gateway.yaml: ok
== a staff member in support may search the handbook
decision: allow
rule:     staff-handbook
listed:   true
logged:   query
Offline: a tool on a configured upstream is assumed to exist; the per-user limit, credentials and the upstream are not checked.
== uBixCollie reads the collection and splits it into cited passages
leave: 2 chunks
pay: 1 chunks
escalation: 2 chunks
== who may see each document
leave: every caller
pay: hr, payroll
escalation: support
```

The serving steps were not run for this example.
