# Applications
RUMDL ?= rumdl

# Linting
lint: lint-markdown

.PHONY: lint-markdown
lint-markdown: adbr/check-lint-excludes ## Lint Markdown
	$(RUMDL) check --no-cache --config "${LINT_CONFIG_DIR}/.rumdl.toml" --exclude "$$(tr ' ' ',' <<< '${ADBR_LINT_EXCLUDES:%=%/**}')" .
