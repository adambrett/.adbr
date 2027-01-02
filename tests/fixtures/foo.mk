ifndef ADBR_LOADED
include .adbr/make/adbr.mk
endif

ADBR_LANGUAGES       += foo
ADBR_LINT_EXCLUDES   += foo_modules/**
ADBR_SECRET_EXCLUDES += foo_modules

adbr/check-lint-excludes: foo/check-root

.PHONY: foo/check-root
foo/check-root:
	[[ ! -f invalid-root ]] || { echo "Invalid Foo root" >&2; exit 1; }

depend: foo/depend
.PHONY: foo/depend
foo/depend:
	test ! -f fail-install
	touch installed

lint: foo/lint
.PHONY: foo/lint
foo/lint: ## Lint Foo
	touch lint-started
	test -f installed

test: foo/test
.PHONY: foo/test
foo/test:
	touch foo-tested
	test -f installed

build: foo/build
.PHONY: foo/build
foo/build:
	touch built

functional-tests: foo/functional-tests
.PHONY: foo/functional-tests
foo/functional-tests:
	touch functional

coverage: foo/coverage
.PHONY: foo/coverage
foo/coverage:
	test ! -f low-foo

clean: foo/clean
.PHONY: foo/clean
foo/clean:
	rm -f foo-output
