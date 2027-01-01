ifndef ADBR_LOADED
include .adbr/make/adbr.mk
endif

ADBR_LANGUAGES += packer

# Variables
PACKER_ROOT ?= .

# Applications
PACKER ?= packer

# Helpers
.PHONY: packer/check-root
packer/check-root:
	[[ -n $$PACKER_ROOT && $$PACKER_ROOT != /* ]] || { echo "PACKER_ROOT must be a relative path" >&2; exit 1; }
	project=$$(pwd -P); \
	cd -P "./$$PACKER_ROOT"; \
	[[ $$PWD == "$$project" || $$PWD == "$$project/"* ]] || { echo "PACKER_ROOT must stay inside the project" >&2; exit 1; }

fmt: packer/fmt

.PHONY: packer/fmt
packer/fmt: packer/check-root
	cd -P "./$$PACKER_ROOT"; \
	$(PACKER) fmt -recursive .

# Dependencies
depend: packer/depend

.PHONY: packer/depend
packer/depend: packer/init

.PHONY: packer/init
packer/init: packer/check-root ## Install Packer plugins
	cd -P "./$$PACKER_ROOT"; \
	$(PACKER) init .

upgrade: packer/upgrade

.PHONY: packer/upgrade
packer/upgrade: packer/check-root
	cd -P "./$$PACKER_ROOT"; \
	$(PACKER) init -upgrade .

# Linting
lint: packer/lint

.PHONY: packer/lint
packer/lint: packer/check-root
	cd -P "./$$PACKER_ROOT"; \
	$(PACKER) fmt -check -recursive .

validate: packer/validate

.PHONY: packer/validate
packer/validate: packer/check-root ## Validate the Packer template
	cd -P "./$$PACKER_ROOT"; \
	$(PACKER) validate .

# Building
.PHONY: packer/build-image
packer/build-image: packer/check-root ## Build the image explicitly
	cd -P "./$$PACKER_ROOT"; \
	$(PACKER) build .
