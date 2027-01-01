# Applications
TYPOS ?= typos

# Linting
lint: lint-spelling

.PHONY: lint-spelling
lint-spelling: adbr/check-lint-excludes ## Check spelling
	$(TYPOS) --hidden --exclude '.git/**' $(foreach dir,${ADBR_LINT_EXCLUDES},--exclude '${dir}/**') .
