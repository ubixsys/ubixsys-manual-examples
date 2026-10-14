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
