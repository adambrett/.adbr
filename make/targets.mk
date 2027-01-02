# Variables
override undefine ADBR_LINT_EXCLUDES
override undefine ADBR_SECRET_EXCLUDES
# Languages can register paths relative to roots set after their includes.
ADBR_LINT_EXCLUDES   = .adbr/**
ADBR_SECRET_EXCLUDES = .git .adbr

# Helpers
.PHONY: all
all: depend .WAIT lint test ## Install dependencies, then lint and test

.PHONY: fmt
fmt: ## Format source files

# Dependencies
.PHONY: depend
depend: ## Install project dependencies

.PHONY: upgrade
upgrade: ## Upgrade dependencies explicitly

# Linting
.PHONY: lint
lint: ## Run shared and language linters

.PHONY: adbr/check-lint-excludes
adbr/check-lint-excludes:

.PHONY: typecheck
typecheck: ## Check static types

.PHONY: validate
validate: ## Validate infrastructure

.PHONY: audit
audit: ## Audit dependencies and infrastructure

# Testing
.PHONY: test
test: ## Run unit and integration tests

.PHONY: unit-tests
unit-tests: ## Run unit tests

.PHONY: integration-tests
integration-tests: ## Run optional integration tests

.PHONY: functional-tests
functional-tests: ## Run optional functional tests

.PHONY: coverage
coverage: ## Require 80% coverage per supported language

# Building
.PHONY: build
build: ## Build applications

# Cleaning
.PHONY: clean
clean: ## Remove build outputs and coverage

.PHONY: clean-all
clean-all: clean ## Run clean and remove local dependencies, caches and saved plans
