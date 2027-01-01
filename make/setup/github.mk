# Applications
ENVSUBST ?= envsubst

# Helpers
.PHONY: adbr/setup/workflow
adbr/setup/workflow: adbr/setup/validate
	[[ -e .adbr/.git ]] || { echo "Expected a Git checkout at .adbr" >&2; exit 1; }
	mkdir -p .github/workflows
	$(GIT) -C .adbr rev-parse --verify HEAD >/dev/null
	tmp=$$(mktemp .github/workflows/build.yml.XXXXXX); trap 'rm -f -- "$$tmp"' EXIT; \
	ADBR_BUILD_RUNNER="$${ADBR_BUILD_RUNNER-ubuntu-latest}" \
	$(ENVSUBST) '$$ADBR_BUILD_RUNNER' < .adbr/templates/build.yml.in > "$$tmp"; \
	chmod 644 "$$tmp"; mv --no-target-directory "$$tmp" .github/workflows/build.yml
