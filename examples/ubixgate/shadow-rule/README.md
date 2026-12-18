# uBixGate: try a deny rule before enforcing it

Manual section: uBixGate, Policy (placeholder, confirm the title).
Requires uBixGate v0.2.0-beta.1 or later: `shadow` on a rule was added in that release.

**Needs a running service:** none. `ubixgate check` and `ubixgate policy explain` read
the config offline.

```sh
sh run.sh
```

A deny rule with `shadow: true` decides nothing. A call it matches is decided by the
other rules, and when the gateway is serving, the call's audit record names the rule in
`shadow_rule` and the metric `ubixgate_shadow_matches_total{rule}` counts it. Read what
it would have stopped, then delete the `shadow` line and reload to enforce it:

```sh
jq -c 'select(.shadow_rule == "no-deletes-yet") | {user, tool, rule}' audit.jsonl
```

Only deny rules may be shadow rules, and a shadow rule hides no tool from the listing.

## Expected output

Taken from a real run of v0.2.0-beta.1.

```text
== the config is valid
ubixgate.yaml: ok
== alice deletes a ticket: allowed, and the shadow rule reports it
decision: allow
rule:     devs-tickets
shadow:   would be denied by rule no-deletes-yet (shadow, not enforced)
listed:   true
Offline: a tool on a configured upstream is assumed to exist; the per-user limit, credentials and the upstream are not checked.
== alice reads a ticket: allowed, no shadow match
decision: allow
rule:     devs-tickets
listed:   true
Offline: a tool on a configured upstream is assumed to exist; the per-user limit, credentials and the upstream are not checked.
```
