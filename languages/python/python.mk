ifndef ADBR_LOADED
include .adbr/make/adbr.mk
endif

ADBR_LANGUAGES       += python
ADBR_LINT_EXCLUDES   += .venv/**
ADBR_SECRET_EXCLUDES += .venv

# Applications
PYTHON ?= python3
UV     ?= uv
RUFF   ?= ruff
TY     ?= ty
PYTEST ?= pytest
FIND   ?= find

# Helpers
fmt: python/fmt

.PHONY: python/fmt
python/fmt: adbr/check-lint-excludes ## Fix and format Python
	read -ra patterns <<< "$$ADBR_LINT_EXCLUDES"; \
	$(UV) run --locked $(RUFF) check --fix "$${patterns[@]/#/--extend-exclude=./}"; \
	$(UV) run --locked $(RUFF) format "$${patterns[@]/#/--extend-exclude=./}"

# Dependencies
depend: python/depend

.PHONY: python/depend
python/depend: ## Sync the locked Python environment
	if [[ -f uv.lock ]]; then $(UV) sync --locked; else $(UV) sync; fi

upgrade: python/upgrade

.PHONY: python/upgrade
python/upgrade: ## Update Python dependencies
	$(UV) lock --upgrade

# Linting
lint: python/lint

.PHONY: python/lint
python/lint: adbr/check-lint-excludes ## Check Python style and formatting
	read -ra patterns <<< "$$ADBR_LINT_EXCLUDES"; \
	$(UV) run --locked $(RUFF) check "$${patterns[@]/#/--extend-exclude=./}"; \
	$(UV) run --locked $(RUFF) format --check "$${patterns[@]/#/--extend-exclude=./}"

typecheck: python/typecheck

.PHONY: python/typecheck
python/typecheck: adbr/check-lint-excludes ## Check Python types
	read -ra patterns <<< "$$ADBR_LINT_EXCLUDES"; \
	$(UV) run --locked $(TY) check "$${patterns[@]/#/--exclude=./}"

audit: python/audit

.PHONY: python/audit
python/audit: ## Audit resolved Python dependencies
	$(UV) audit --locked

# Testing
test: python/test

.PHONY: python/test
python/test: python/unit-tests python/integration-tests ## Run Python tests

unit-tests: python/unit-tests

.PHONY: python/unit-tests
python/unit-tests:
	$(UV) run --locked $(PYTEST) --import-mode=importlib tests/unit

integration-tests: python/integration-tests

.PHONY: python/integration-tests
python/integration-tests:
	if [[ -d tests/integration ]]; then \
		$(UV) run --locked $(PYTEST) --import-mode=importlib tests/integration || [[ $$? == 5 ]]; \
	fi

functional-tests: python/functional-tests

.PHONY: python/functional-tests
python/functional-tests:
	if [[ -d tests/functional ]]; then \
		$(UV) run --locked $(PYTEST) --import-mode=importlib tests/functional || [[ $$? == 5 ]]; \
	fi

coverage: python/coverage

.PHONY: python/coverage
python/coverage: ## Require 80% combined Python unit and integration coverage
	$(UV) run --locked $(PYTEST) --import-mode=importlib --cov=src --cov-fail-under=80 \
		--cov-config=.adbr/languages/python/coverage.ini tests/unit $(wildcard tests/integration)

# Building
build: python/build

.PHONY: python/build
python/build: ## Build distributions for packaged projects
	packaged=$$($(PYTHON) -c 'import sys, tomllib; print("build-system" in tomllib.load(sys.stdin.buffer))' < pyproject.toml); \
	if [[ $$packaged == True ]]; then $(UV) build --clear --out-dir ./dist; fi

# Cleaning
clean: python/clean

.PHONY: python/clean
python/clean: python/clean-coverage ## Remove Python distributions and coverage
	rm -rf -- ./dist

.PHONY: python/clean-coverage
python/clean-coverage: ## Remove Python coverage data and reports
	rm -f -- .coverage
	rm -rf -- htmlcov

.PHONY: python/clean-venv
python/clean-venv: ## Remove the Python virtual environment
	rm -rf -- .venv

.PHONY: python/clean-cache
python/clean-cache: ## Remove Python bytecode and tool caches
	rm -rf -- .pytest_cache .ruff_cache __pycache__
	for dir in src tests; do \
		if [[ -d $$dir ]]; then $(FIND) "$$dir" -type d -name __pycache__ -prune -exec rm -rf -- {} +; fi; \
	done

clean-all: python/clean-all

.PHONY: python/clean-all
python/clean-all: python/clean python/clean-venv python/clean-cache
