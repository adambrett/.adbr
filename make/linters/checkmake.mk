# Applications
CHECKMAKE ?= checkmake

# Linting
lint: lint-make

.PHONY: lint-make
lint-make: ## Lint Makefiles
	$(CHECKMAKE) --config "${LINT_CONFIG_DIR}/.checkmake.ini" Makefile
