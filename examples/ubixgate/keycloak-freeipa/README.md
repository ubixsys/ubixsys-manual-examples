# uBixGate with FreeIPA users, through Keycloak

Manual section: uBixGate, Identity (placeholder, confirm the title).
Requires uBixGate v0.3.0-beta.1 or later: the `reports` upstream uses token exchange,
which v0.3.0-beta.1 added.

**Needs a running service:** none for this script, which checks the gateway config and
its rules offline. The setup it describes needs FreeIPA, Keycloak and Vault.

```sh
sh run.sh
```

## Why Keycloak sits in between

FreeIPA holds the accounts and groups, but it does not issue OpenID Connect tokens, and
uBixGate only accepts those: an MCP client sends a bearer token and the gateway checks it
against the issuer's published keys. Keycloak reads users and groups from FreeIPA over LDAP
and issues the tokens. The gateway never talks to FreeIPA and never sees a password.

## Keycloak setup

These steps are the shape of the setup; they were not run for this example. Names in
`monospace` are Keycloak's own.

1. **A realm** for your agents, here `work`, so its issuer is
   `https://sso.example.com/realms/work`.
2. **User federation, LDAP provider**, pointing at FreeIPA:
   - Connection URL `ldaps://ipa.example.com`, trusting the FreeIPA CA certificate.
   - Bind with a read-only FreeIPA service account (a system account under
     `cn=sysaccounts,cn=etc`).
   - Users DN `cn=users,cn=accounts,dc=example,dc=com`; username and RDN attribute `uid`;
     UUID attribute `ipaUniqueID`; edit mode `READ_ONLY`.
   - A `group-ldap-mapper` with groups DN `cn=groups,cn=accounts,dc=example,dc=com`,
     membership attribute `member`, so FreeIPA groups become Keycloak groups.
3. **A client for the agents** (for example `mcp-agents`), public, with the device
   authorization grant or the authorization code flow with PKCE, whichever your MCP
   clients use. Add to its tokens:
   - a `Group Membership` mapper, claim `groups`, *full group path* off, so the token says
     `mcp-support`, not `/mcp-support`;
   - an `Audience` mapper with the gateway's URL, `https://mcp.example.com/mcp`, which
     the gateway requires in `aud`.
   Keep access tokens short-lived (5 to 15 minutes).
4. **For token exchange only:** a confidential client `ubixgate` with standard token
   exchange enabled, allowed to exchange for the upstream's audience (`reports`). Put its
   secret in Vault at `secret/data/ubixgate/keycloak`. Keycloak also expects the caller's
   token to name `ubixgate` in its `aud`, so add a second audience to the agents' client.

## Gateway side

`ubixgate.yaml` points `identity` at the realm and takes the user from
`preferred_username` (the FreeIPA `uid`) and the groups from `groups`. Only groups named
`mcp-*` appear in the rules, so a FreeIPA group such as `admins` grants nothing by itself.

Two upstreams show the two ways to give a tool a per-user credential:

| Upstream | Where each user's token comes from |
|---|---|
| `tickets` | A secret an administrator stores in Vault for each person, at a `{user}` path |
| `reports` | Token exchange (RFC 8693): on each call the gateway trades the caller's Keycloak token, as client `ubixgate`, for one Keycloak issues for `reports` in the same person's name. Nothing is stored per user. The caller's own token goes to Keycloak, never to the tool |

`catalog_path` on `reports` is a service secret used only to list the tool's tools. The
offline checks below do not reach Keycloak, so they show the rules, not an exchange; token
exchange in uBixGate is so far tested against a fake provider, not a real Keycloak.

## Expected output

Taken from a real run of v0.3.0-beta.1. The script exits 1 because its last check is
a denial, which is what `policy explain` reports with exit code 1.

```text
== the config is valid
ubixgate.yaml: ok
== jdoe, in the FreeIPA group mcp-support, may use the ticket tools
decision: allow
rule:     support-tickets
listed:   true
Offline: a tool on a configured upstream is assumed to exist; the per-user limit, credentials and the upstream are not checked.
== asmith, in mcp-reports, may use the reports tools, whose token comes by exchange
decision: allow
rule:     analysts-reports
listed:   true
Offline: a tool on a configured upstream is assumed to exist; the per-user limit, credentials and the upstream are not checked.
== an administrator without an mcp- group is refused
decision: deny
rule:     default-deny
listed:   false
Offline: a tool on a configured upstream is assumed to exist; the per-user limit, credentials and the upstream are not checked.
```
