export

# Recursive Make invocations must load their own copy of the framework.
unexport ADBR_LOADED := true

SHELL := /usr/bin/env bash -o errexit -o nounset -o pipefail

MAKEFLAGS += --warn-undefined-variables
MAKEFLAGS += --no-builtin-rules

VERBOSE ?= false
ifeq (${VERBOSE}, false)
	MAKEFLAGS += --silent
endif

.DEFAULT_GOAL := all

# Applications
AWK  ?= awk
SORT ?= sort

# Make Helpers
.PHONY: help
help: ## List available targets
	$(AWK) -F ':.*## ' '/^[a-zA-Z0-9_\/%-]+:.*## / { printf "%-32s%s\n", $$1, $$2 }' ${MAKEFILE_LIST} | $(SORT)

print-%:
	printf '%s = %s\n' "$*" "$($*)"
