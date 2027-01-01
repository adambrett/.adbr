# Applications
YAML_LINT ?= yaml-lint

# Linting
lint: lint-yaml

.PHONY: lint-yaml
lint-yaml: adbr/check-lint-excludes ## Lint YAML
	printf '/%s/\n' ${ADBR_LINT_EXCLUDES} | $(YAML_LINT) --config "${LINT_CONFIG_DIR}/.yamllint" .
