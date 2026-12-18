# uBixGate: a stdio server with each person's own token

Manual section: uBixGate, Credentials (placeholder, confirm the title).
Requires uBixGate v0.2.0-beta.1 or later: per-user credentials on stdio upstreams,
`max_processes` and `idle_timeout` were added in that release.

**Needs a running service:** none for this script, which checks the config offline.
Serving it needs Vault with a secret at `secret/data/mcp/tracker/<user>` for each
person, one at `secret/data/mcp/tracker/catalog`, and the `tracker-mcp` command.

```sh
sh run.sh
```

A stdio server gets its credential as an environment variable when it starts, so a
per-user credential means one process per caller. The gateway starts a caller's
process on their first call with their secret, stops it after `idle_timeout` unused,
and runs at most `max_processes` (defaults 10 and 10m). At the limit it stops the least
recently used idle process; if every process has a call in flight, the new caller's
call fails rather than waits. A separate process started with `catalog_path` lists the
tools, so the listing never depends on one person's secret. All processes run as the
gateway's own operating system user.

## Expected output

Taken from a real run of v0.2.0-beta.1.

```text
== the config is valid
ubixgate.yaml: ok
== without catalog_path the gateway refuses it
config: upstreams[0] (tracker): a per-user credential needs catalog_path, without {user}, to list tools
== bob (staff) may call it
decision: allow
rule:     staff-tracker
listed:   true
Offline: a tool on a configured upstream is assumed to exist; the per-user limit, credentials and the upstream are not checked.
```
