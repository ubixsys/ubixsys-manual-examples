# `make check` is the single gate: run it locally before you push, and CI runs
# exactly the same target.
SHELL := /bin/sh
SCRIPTS := $(wildcard scripts/*.sh) $(wildcard examples/*/*/*.sh) tests/run.sh

.PHONY: check lint test briefs

check: lint test briefs

lint:
	yamllint -c .yamllint .yamllint .gitlab-ci.yml ci/ examples/
	shellcheck $(SCRIPTS)

test:
	sh tests/run.sh

briefs:
	sh scripts/check-brief.sh briefs/*.md
