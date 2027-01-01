override LINT_CONFIG_DIR := .

include make/preamble.mk
include make/targets.mk
include make/linters/*.mk
include languages/bash/bash.mk
include languages/hugo/hugo.mk

# Variables
HUGO_ROOT := website

ADBR_LANGUAGES := $(patsubst languages/%/,%,$(sort $(dir $(wildcard languages/*/*.mk))))

# CI runs each language suite separately.
ifeq ($(value CI),true)
ADBR_LANGUAGE_TESTS ?=
else
ADBR_LANGUAGE_TESTS ?= ${ADBR_LANGUAGES}
endif

# Applications
MISE ?= mise

# Linting
.PHONY: lint-make
lint-make: lint-includes

.PHONY: lint-includes
lint-includes:
	$(CHECKMAKE) --config .checkmake-includes.ini make/*.mk make/*/*.mk languages/*/*.mk

# Testing
.PHONY: test
test: test-languages

.PHONY: unit-tests
unit-tests: test-languages

.PHONY: test-languages
test-languages: ## Run the selected language suites
	for language in $$ADBR_LANGUAGE_TESTS; do \
		$(MISE) --cd "languages/$$language" exec -- $(BATS) tests; \
	done
