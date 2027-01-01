ifndef ADBR_LOADED
include .adbr/make/adbr.mk
endif

ADBR_LANGUAGES     += node
ADBR_LINT_EXCLUDES += node_modules

# Applications
NPM ?= npm
TSC ?= ./node_modules/.bin/tsc

# Helpers
fmt: node/fmt

.PHONY: node/fmt
node/fmt:
	$(NPM) run format

# Dependencies
depend: node/depend

.PHONY: node/depend
node/depend: ## Install npm dependencies
	if [[ -f package-lock.json || -f npm-shrinkwrap.json ]]; then $(NPM) ci; else $(NPM) install; fi

upgrade: node/upgrade

.PHONY: node/upgrade
node/upgrade: ## Update npm dependencies
	$(NPM) update

# Linting
lint: node/lint

.PHONY: node/lint
node/lint:
	$(NPM) run lint

typecheck: node/typecheck

.PHONY: node/typecheck
node/typecheck: ## Check TypeScript projects
	if [[ -f tsconfig.json ]]; then $(TSC) --noEmit; fi

audit: node/audit

.PHONY: node/audit
node/audit: ## Audit npm dependencies
	$(NPM) audit

# Testing
test: node/test

.PHONY: node/test
node/test: node/unit-tests node/integration-tests ## Run Node tests

unit-tests: node/unit-tests

.PHONY: node/unit-tests
node/unit-tests:
	$(NPM) run test:unit

integration-tests: node/integration-tests

.PHONY: node/integration-tests
node/integration-tests:
	$(NPM) run --if-present test:integration

functional-tests: node/functional-tests

.PHONY: node/functional-tests
node/functional-tests:
	$(NPM) run --if-present test:e2e

coverage: node/coverage

.PHONY: node/coverage
node/coverage:
	$(NPM) run test:coverage

# Building
build: node/build

.PHONY: node/build
node/build:
	rm -rf -- ./dist
	$(NPM) run build

# Cleaning
clean: node/clean

.PHONY: node/clean
node/clean:
	rm -rf -- ./dist ./coverage

.PHONY: node/clean-modules
node/clean-modules: ## Remove installed npm dependencies
	rm -rf -- ./node_modules

clean-all: node/clean-all

.PHONY: node/clean-all
node/clean-all: node/clean node/clean-modules
