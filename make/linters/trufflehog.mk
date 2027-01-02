# Applications
TRUFFLEHOG ?= trufflehog

# Linting
lint: lint-secrets

.PHONY: lint-secrets
lint-secrets: adbr/check-lint-excludes ## Scan for secrets
	read -ra paths <<< "$$ADBR_SECRET_EXCLUDES"; \
	$(TRUFFLEHOG) filesystem . \
		--exclude-paths=<(for path in "$${paths[@]}"; do \
			case "$$path" in \
				'**/'*) printf '(^|/)\\Q%s\\E(/|$$)\n' "$${path:3}" ;; \
				*) printf '^([.]/)?\\Q%s\\E(/|$$)\n' "$$path" ;; \
			esac; \
		done) \
		--github-actions --no-verification --no-update --fail --fail-on-scan-errors
