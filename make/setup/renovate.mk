# Helpers
.PHONY: adbr/setup/renovate
adbr/setup/renovate: adbr/setup/validate
	tmp=$$(mktemp renovate.json.XXXXXX); trap 'rm -f -- "$$tmp"' EXIT; \
	cp .adbr/templates/renovate.json "$$tmp"; \
	chmod 644 "$$tmp"; mv --no-target-directory "$$tmp" renovate.json
