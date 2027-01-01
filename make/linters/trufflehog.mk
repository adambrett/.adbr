# Applications
TRUFFLEHOG ?= trufflehog

# Linting
lint: lint-secrets

.PHONY: lint-secrets
lint-secrets: adbr/check-lint-excludes ## Scan for secrets
	$(TRUFFLEHOG) filesystem . \
		--exclude-paths=<(printf '^([.]/)?\\Q%s\\E(/|$$)\n' .git ${ADBR_LINT_EXCLUDES}) \
		--github-actions --no-verification --no-update --fail --fail-on-scan-errors
