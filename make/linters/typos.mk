# Applications
TYPOS ?= typos

# Linting
lint: lint-spelling

.PHONY: lint-spelling
lint-spelling: adbr/check-lint-excludes ## Check spelling
	read -ra patterns <<< "$$ADBR_LINT_EXCLUDES"; \
	$(TYPOS) --hidden --exclude '.git/**' "$${patterns[@]/#/--exclude=}" .
