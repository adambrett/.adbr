ifndef ADBR_LOADED
include .adbr/make/adbr.mk
endif

ADBR_LANGUAGES       += hugo
ADBR_LINT_EXCLUDES   += .hugo_cache/**
ADBR_SECRET_EXCLUDES += .hugo_cache

# Variables
HUGO_ROOT                   ?= .
HUGO_ENVIRONMENT            ?= production
HUGO_PORT                   ?= 1313
HUGO_CHECK_UNUSED_TEMPLATES ?= true

HUGO_BIOME_FLAGS := --config-path=${LINT_CONFIG_DIR}/languages/hugo/biome-hugo.json --no-errors-on-unmatched

ifneq ($(wildcard theme.toml),)
override HUGO_LAYOUTS := layouts
else
override HUGO_LAYOUTS = ./${HUGO_ROOT}/layouts
endif

override HUGO_CACHEDIR := $(abspath .hugo_cache)

# Keep the server's development environment by default.
unexport HUGO_ENVIRONMENT

# Applications
BIOME     ?= biome
GOTMPLFMT ?= gotmplfmt
HUGO      ?= hugo

# Helpers
.PHONY: hugo/check-root
hugo/check-root:
	[[ -n $$HUGO_ROOT && $$HUGO_ROOT != /* ]] || { echo "HUGO_ROOT must be a relative path" >&2; exit 1; }
	project=$$(pwd -P); \
	cd -P "./$$HUGO_ROOT"; \
	[[ $$PWD == "$$project" || $$PWD == "$$project/"* ]] || { echo "HUGO_ROOT must stay inside the project" >&2; exit 1; }

.PHONY: hugo/run
hugo/run: hugo/check-root ## Serve drafts with live reload
	cd -P "./$$HUGO_ROOT"; \
	$(HUGO) server --buildDrafts --disableFastRender --port "${HUGO_PORT}"

fmt: hugo/fmt

.PHONY: hugo/fmt
hugo/fmt: hugo/check-root ## Format Hugo templates, CSS and SCSS
	if [[ -d "$$HUGO_LAYOUTS" ]]; then $(GOTMPLFMT) -w "$$HUGO_LAYOUTS"; fi
	$(BIOME) check ${HUGO_BIOME_FLAGS} --write --linter-enabled=false

# Dependencies
depend: hugo/depend

.PHONY: hugo/depend
hugo/depend: hugo/check-root ## Resolve Hugo Modules
	cd -P "./$$HUGO_ROOT"; \
	if [[ -f go.mod ]]; then $(HUGO) mod graph --environment "${HUGO_ENVIRONMENT}"; fi

upgrade: hugo/upgrade

.PHONY: hugo/upgrade
hugo/upgrade: hugo/check-root ## Upgrade Hugo Modules
	cd -P "./$$HUGO_ROOT"; \
	if [[ -f go.mod ]]; then $(HUGO) mod get -u; fi

# Linting
lint: hugo/lint

.PHONY: hugo/lint
hugo/lint: hugo/check-root ## Check templates and styles and render without publishing
	if [[ -d "$$HUGO_LAYOUTS" ]]; then \
		files=$$($(GOTMPLFMT) -l "$$HUGO_LAYOUTS"); \
		[[ -z $$files ]] || { printf 'Run make hugo/fmt to format these templates\n%s\n' "$$files" >&2; exit 1; }; \
	fi
	$(BIOME) check ${HUGO_BIOME_FLAGS} --formatter-enabled=false
	cd -P "./$$HUGO_ROOT"; \
	$(HUGO) --environment "${HUGO_ENVIRONMENT}" --renderToMemory --noBuildLock --minify \
		--printPathWarnings --printUnusedTemplates="$$HUGO_CHECK_UNUSED_TEMPLATES" --panicOnWarning

# Building
build: hugo/build

.PHONY: hugo/build
hugo/build: hugo/check-root ## Build the minified site in its public directory
	cd -P "./$$HUGO_ROOT"; \
	[[ ! -L public ]] || { echo "Refusing linked public directory" >&2; exit 1; }; \
	$(HUGO) --environment "${HUGO_ENVIRONMENT}" --gc --minify --cleanDestinationDir --destination ./public

# Cleaning
clean: hugo/clean

.PHONY: hugo/clean
hugo/clean: hugo/check-root ## Remove generated site output
	cd -P "./$$HUGO_ROOT"; \
	rm -rf -- ./public

.PHONY: hugo/clean-cache
hugo/clean-cache: hugo/check-root ## Remove Hugo caches and build lock
	rm -rf -- .hugo_cache
	cd -P "./$$HUGO_ROOT"; \
	if [[ ! -L resources ]]; then rm -rf -- resources/_gen; fi; \
	rm -f -- .hugo_build.lock

clean-all: hugo/clean-all

.PHONY: hugo/clean-all
hugo/clean-all: hugo/clean hugo/clean-cache ## Remove site output and project-local caches
