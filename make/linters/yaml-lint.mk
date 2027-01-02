# Applications
YAML_LINT ?= yaml-lint

# Linting
lint: lint-yaml

.PHONY: lint-yaml
lint-yaml: adbr/check-lint-excludes ## Lint YAML
	read -ra patterns <<< "$$ADBR_LINT_EXCLUDES"; \
	printf '/%s\n' "$${patterns[@]}" | $(YAML_LINT) --config "${LINT_CONFIG_DIR}/.yamllint" .
