ifndef ADBR_LOADED
include .adbr/make/adbr.mk
endif

ADBR_LANGUAGES       += golang
ADBR_LINT_EXCLUDES   += vendor/**
ADBR_SECRET_EXCLUDES += vendor

# Variables
GO_BUILD_TAGS ?=
GO_LINT_TAGS   = integration,e2e,${GO_BUILD_TAGS}

# Applications
GO               ?= go
GO_TEST_COVERAGE ?= go-test-coverage
GOLANGCI_LINT    ?= golangci-lint
GOVULNCHECK      ?= govulncheck

# Helpers
fmt: golang/fmt

.PHONY: golang/fmt
golang/fmt: ## Format Go source
	$(GOLANGCI_LINT) fmt ./...

# Dependencies
depend: golang/depend

.PHONY: golang/depend
golang/depend: ## Download Go dependencies
	$(GO) mod download

upgrade: golang/upgrade

.PHONY: golang/upgrade
golang/upgrade: ## Upgrade Go dependencies
	$(GO) get -u -t ./...
	$(GO) mod tidy
	if [[ -f vendor/modules.txt && ! -L vendor ]]; then $(GO) mod vendor; fi

.PHONY: golang/tidy
golang/tidy: ## Tidy module declarations
	$(GO) mod tidy

.PHONY: golang/vendor
golang/vendor: ## Vendor module dependencies
	$(GO) mod vendor

# Linting
lint: golang/lint

.PHONY: golang/lint
golang/lint: ## Check modules and Go source
	$(GO) mod tidy -diff
	$(GOLANGCI_LINT) fmt --diff ./...
	$(GOLANGCI_LINT) run --build-tags="${GO_LINT_TAGS}"

audit: golang/audit

.PHONY: golang/audit
golang/audit: ## Check for reachable vulnerabilities
	$(GOVULNCHECK) -tags="${GO_BUILD_TAGS}" ./...

# Testing
test: golang/test

.PHONY: golang/test
golang/test: golang/unit-tests golang/integration-tests ## Run Go tests

unit-tests: golang/unit-tests

.PHONY: golang/unit-tests
golang/unit-tests:
	$(GO) test -race -tags="${GO_BUILD_TAGS}" ./...

integration-tests: golang/integration-tests

.PHONY: golang/integration-tests
golang/integration-tests:
	if [[ -d cmd ]]; then $(GO) test -race -count=1 -tags="integration,${GO_BUILD_TAGS}" ./cmd/...; else echo "No integration tests found"; fi

functional-tests: golang/functional-tests

.PHONY: golang/functional-tests
golang/functional-tests:
	if [[ -d e2e ]]; then $(GO) test -race -count=1 -tags="e2e,${GO_BUILD_TAGS}" ./e2e/...; else echo "No functional tests found"; fi

coverage: golang/coverage

.PHONY: golang/coverage
golang/coverage: ## Require 80% combined Go unit and integration coverage
	rm -f -- cover.out
	$(GO) test -race -count=1 -tags="integration,${GO_BUILD_TAGS}" -coverpkg=./... -coverprofile=cover.out ./...
	$(GO_TEST_COVERAGE) --profile=cover.out --threshold-total=80

# Building
build: golang/build

.PHONY: golang/build
golang/build: ## Compile Go packages and write commands to ./bin
	[[ ! -L bin ]] || { echo "Refusing to build into symlink ./bin" >&2; exit 1; }
ifneq ($(wildcard cmd/),)
	# An explicit GOBIN hides cross-compiled targets from go list.
	duplicates=$$(GOBIN= $(GO) list -tags="${GO_BUILD_TAGS}" \
		-f '{{if eq .Name "main"}}{{.Target}}{{end}}' ./cmd/... | $(SORT) -f | uniq -di); \
	[[ -z "$$duplicates" ]] || { echo "Duplicate Go command: $${duplicates##*/}" >&2; exit 1; }
	rm -rf -- ./bin
	$(GO) build -tags="${GO_BUILD_TAGS}" -o ./bin/ ./cmd/...
else
	rm -rf -- ./bin
	$(GO) build -tags="${GO_BUILD_TAGS}" ./...
endif

# Cleaning
clean: golang/clean

.PHONY: golang/clean
golang/clean: ## Remove Go binaries and coverage
	rm -rf -- ./bin
	rm -f -- cover.out

clean-all: golang/clean-all

.PHONY: golang/clean-all
golang/clean-all: golang/clean
