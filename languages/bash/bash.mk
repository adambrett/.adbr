ifndef ADBR_LOADED
include .adbr/make/adbr.mk
endif

ADBR_LANGUAGES += bash

# Applications
BATS       ?= bats
SHELLCHECK ?= shellcheck
SHFMT      ?= shfmt
XARGS      ?= xargs

# Helpers
fmt: bash/fmt

.PHONY: bash/fmt
bash/fmt: ## Format Bash and Bats
	$(SHFMT) --write .

# Linting
lint: bash/lint

.PHONY: bash/lint
bash/lint: ## Check shell scripts and tests
	$(SHFMT) --find=0 . | $(XARGS) --null --no-run-if-empty $(SHELLCHECK) --
	$(SHFMT) --diff .

# Testing
test: bash/test

.PHONY: bash/test
bash/test: bash/unit-tests bash/integration-tests ## Run Bash tests

unit-tests: bash/unit-tests

.PHONY: bash/unit-tests
bash/unit-tests:
	$(BATS) --recursive tests/unit

integration-tests: bash/integration-tests

.PHONY: bash/integration-tests
bash/integration-tests:
	if [[ -d tests/integration ]]; then $(BATS) --recursive --allow-empty-suite tests/integration; else echo "No integration tests found"; fi

functional-tests: bash/functional-tests

.PHONY: bash/functional-tests
bash/functional-tests:
	if [[ -d tests/functional ]]; then $(BATS) --recursive --allow-empty-suite tests/functional; else echo "No functional tests found"; fi
