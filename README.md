# ubixsys-manual-examples

Tested, copyable examples for the ubixsys.com manual on running AI coding
agents safely: CI YAML, helper scripts and agent briefs. Each example is
exercised by this repository's own CI, so it does not drift out of date.

The examples are illustrative. Read them, then adapt them to your project.

## Examples

| Example | What it shows | Manual section |
| --- | --- | --- |
| [`ci/gitlab-ci-gated.yml`](ci/gitlab-ci-gated.yml) | Merge-request pipeline with one gate and approval as a failing check | Pipelines and gates |
| [`Makefile`](Makefile) | A single `make check` run locally and in CI | Pipelines and gates |
| [`scripts/ratchet.sh`](scripts/ratchet.sh) | A quality bar that can only tighten | Pipelines and gates |
| [`scripts/check-scope.sh`](scripts/check-scope.sh) | Fail when a branch strays outside its allowed paths | Lanes |
| [`briefs/bugfix-brief.md`](briefs/bugfix-brief.md) | An agent brief that says what "done" means and to plan first | Briefs and decisions |
| [`scripts/check-brief.sh`](scripts/check-brief.sh) | Lint that a brief has the required sections | Briefs and decisions |

## Tool examples

Runnable examples for individual uBixSys tools live under
`examples/<tool>/<example>/`. Each one is pinned to a released version of the
tool and uses only features from that release.

| Example | What it shows | Needs a running service | Manual section (placeholder) |
| --- | --- | --- | --- |
| [`examples/ubixvault/quickstart-kv`](examples/ubixvault/quickstart-kv) | Init, unseal, KV v2 write and read (v1.5.0) | uBixVault server | uBixVault: Quickstart |
| [`examples/ubixvault/scoped-token`](examples/ubixvault/scoped-token) | Read-only policy and token: 200 on read, 403 on write | uBixVault server | uBixVault: Policies and tokens |
| [`examples/ubixvault/token-max-ttl`](examples/ubixvault/token-max-ttl) | Per-role `token_max_ttl` (1.5.0) | uBixVault server | uBixVault: Authentication |
| [`examples/ubixvault/read-from-app`](examples/ubixvault/read-from-app) | Read a secret from PHP, Python and Go (HashiCorp's client) (v1.9.0) | uBixVault server | Guides: Hand a job one secret |
| [`examples/ubixcore/first-endpoint`](examples/ubixcore/first-endpoint) | A route, controller and test that pass `code:review` (v0.47.0) | none | uBixCore: Your first endpoint |
| [`examples/ubixcore/password-pepper`](examples/ubixcore/password-pepper) | Argon2id with a pepper from uBixVault (v0.47.0, uBixVault v1.9.0) | uBixVault server | Guides: Store passwords in a uBixCore app |
| [`examples/ubixgate/shadow-rule`](examples/ubixgate/shadow-rule) | A deny rule in shadow: reported, not enforced (v0.2.0-beta.1) | none | uBixGate: Policy |
| [`examples/ubixgate/per-user-stdio`](examples/ubixgate/per-user-stdio) | A stdio server run once per caller with their own token (v0.2.0-beta.1) | none to check; Vault to serve | uBixGate: Credentials |
| [`examples/ubixgate/keycloak-freeipa`](examples/ubixgate/keycloak-freeipa) | FreeIPA users and groups through Keycloak, with one upstream by token exchange, checked by the gateway's rules (v0.3.0-beta.1) | none to check; FreeIPA, Keycloak and Vault to serve | uBixGate: Identity |
| [`examples/ubixcollie/behind-ubixgate`](examples/ubixcollie/behind-ubixgate) | Access keys in a collection, sent per caller by the gateway (uBixCollie v0.1.0-beta.4, uBixGate v0.2.0-beta.1) | none to check; PostgreSQL, Vault and an IdP to serve | uBixCollie: Access keys |
| [`examples/replikate/label-selector-sync`](examples/replikate/label-selector-sync) | Sync a ConfigMap by namespace label (v1.4.0) | Kubernetes cluster with Replikate | Replikate: Getting started |
| [`examples/replikate/sync-all-namespaces`](examples/replikate/sync-all-namespaces) | Sync a Secret into every namespace | Kubernetes cluster with Replikate | Replikate: Getting started |
| [`examples/replikate/multi-namespace-spokes`](examples/replikate/multi-namespace-spokes) | Several namespaces per spoke cluster (1.4.0) | Hub and spoke clusters | Replikate: Cross-cluster replication |

CI lints the scripts and YAML of these examples; it does not run them, because
most need a service and the rest need the tool's binary.

### Prerequisites

`sh`, `curl` and `jq` for the uBixVault scripts; `kubectl` for the Replikate
manifests; the `ubixgate` and `ubixcollie` commands for theirs. Each example's README lists what it needs.

### Running an example

Open the example's directory, read its README, and run the command it shows. The
README also shows the expected output.

### Adding an example

1. Create `examples/<tool>/<example>/`.
2. Add the script or config (`run.sh`, `*.yaml`). Scripts must pass `shellcheck`
   and YAML must pass `yamllint`; `make check` runs both.
3. Add a `README.md` there with the manual section, the tool version it is based
   on, whether it needs a running service, the command, and the expected output.
   Say honestly if the output was not taken from a real run.
4. Add a row to the table above.

## Running the checks

You need `make`, `git`, [`yamllint`](https://yamllint.readthedocs.io/) and
[`shellcheck`](https://www.shellcheck.net/).

```sh
make check
```

This lints the YAML and shell scripts, runs the script tests in
`tests/run.sh` against throwaway git repositories, and validates the briefs.
CI runs the same command on merge requests and on `dev`.

## Licence

BSD 3-Clause. See [LICENSE](LICENSE).
