# Applications
TRUFFLEHOG ?= trufflehog

# Linting
lint: lint-secrets

.PHONY: lint-secrets
lint-secrets: adbr/check-lint-excludes ## Scan for secrets
	$(TRUFFLEHOG) filesystem . \
		--exclude-paths=<( \
			printf '^([.]/)?\\Q%s\\E(/|$$)\n' .git $(filter-out **/%,${ADBR_LINT_DIRS}); \
			for dir in ${ADBR_DEPENDENCY_DIRS}; do printf '(^|/)\\Q%s\\E(/|$$)\n' "$$dir"; done) \
		--github-actions --no-verification --no-update --fail --fail-on-scan-errors
