# Applications
ACTIONLINT ?= actionlint
ZIZMOR     ?= zizmor

# Linting
lint: lint-actions

.PHONY: lint-actions
lint-actions: ## Check GitHub workflows and composite actions
	shopt -s nullglob globstar; \
	workflows=(.github/workflows/*.{yml,yaml}); \
	actions=(.github/actions/**/action.{yml,yaml}); \
	if (( $${#workflows[@]} )); then $(ACTIONLINT); fi; \
	if (( $${#workflows[@]} + $${#actions[@]} )); then \
		$(ZIZMOR) --offline --min-confidence medium --min-severity medium --strict-collection .github; \
	fi
