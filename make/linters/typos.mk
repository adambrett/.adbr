# Applications
TYPOS ?= typos

# Linting
lint: lint-spelling

.PHONY: lint-spelling
lint-spelling: adbr/check-lint-excludes ## Check spelling
	$(TYPOS) --hidden --exclude '.git/**' $(foreach glob,${ADBR_LINT_GLOBS},--exclude '${glob}') .
