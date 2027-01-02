# Applications
YAML_LINT ?= yaml-lint

# Linting
lint: lint-yaml

.PHONY: lint-yaml
lint-yaml: adbr/check-lint-excludes ## Lint YAML
	printf '/%s\n' $(foreach path,${ADBR_LINT_EXCLUDES},'${path}') | $(YAML_LINT) --config "${LINT_CONFIG_DIR}/.yamllint" .
