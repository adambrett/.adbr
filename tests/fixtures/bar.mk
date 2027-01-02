ifndef ADBR_LOADED
include .adbr/make/adbr.mk
endif

ADBR_LANGUAGES       += bar
ADBR_LINT_EXCLUDES   += bar_modules/**
ADBR_SECRET_EXCLUDES += bar_modules

test: bar/test
.PHONY: bar/test
bar/test: ## Test Bar
	touch bar-tested

coverage: bar/coverage
.PHONY: bar/coverage
bar/coverage:
	test ! -f low-bar

clean: bar/clean
.PHONY: bar/clean
bar/clean:
	rm -f bar-output

clean-all: bar/clean-cache
.PHONY: bar/clean-cache
bar/clean-cache:
	rm -f bar-cache
