ifndef ADBR_LOADED
include .adbr/make/adbr.mk
endif

ADBR_LANGUAGES       += terraform
ADBR_LINT_EXCLUDES   += ${TF_MODULE_CACHE}/**
ADBR_SECRET_EXCLUDES += ${TF_MODULE_CACHE}

# Variables
TF_ROOT         ?= .
TF_AUTO_APPROVE ?= false
TF_MODULE_CACHE  = $(patsubst ./%,%,${TF_ROOT:%/=%}/.terraform)

# Applications
TOFU         ?= tofu
TFLINT       ?= tflint
TRIVY        ?= trivy
TF_SUMMARIZE ?= tf-summarize

# Helpers
adbr/check-lint-excludes: terraform/check-root

.PHONY: terraform/check-root
terraform/check-root:
	[[ $$TF_ROOT =~ ^[a-zA-Z0-9_./-]+$$ && $$TF_ROOT != /* && /$$TF_ROOT/ != */../* && \
		$$TF_ROOT != *//* && $$TF_ROOT/ != */./* ]] || { \
		echo "TF_ROOT must be . or a relative path like infrastructure/prod" >&2; exit 1; \
	}
	project=$$(pwd -P); \
	cd -P "./$$TF_ROOT"; \
	[[ $$PWD == "$$project" || $$PWD == "$$project/"* ]] || { echo "TF_ROOT must stay inside the project" >&2; exit 1; }

.PHONY: terraform/plan
terraform/plan: terraform/check-root ## Preview changes and summarise the plan
	cd -P "./$$TF_ROOT"; \
	dir=$$(mktemp --directory); trap 'rm -rf -- "$$dir"' EXIT; \
	$(TOFU) plan -out="$$dir/tfplan"; \
	$(TOFU) show -json "$$dir/tfplan" > "$$dir/tfplan.json"; \
	$(TF_SUMMARIZE) "$$dir/tfplan.json"

.PHONY: terraform/apply
terraform/apply: terraform/check-root ## Apply changes with interactive approval by default
ifeq (${TF_AUTO_APPROVE},true)
	cd -P "./$$TF_ROOT"; \
	$(TOFU) apply -auto-approve
else
	cd -P "./$$TF_ROOT"; \
	$(TOFU) apply
endif

fmt: terraform/fmt

.PHONY: terraform/fmt
terraform/fmt: terraform/check-root
	cd -P "./$$TF_ROOT"; \
	$(TOFU) fmt -recursive

# Dependencies
depend: terraform/depend

.PHONY: terraform/depend
terraform/depend: terraform/init
	cd -P "./$$TF_ROOT"; \
	$(TFLINT) --init

.PHONY: terraform/init
terraform/init: terraform/check-root ## Initialise OpenTofu
	cd -P "./$$TF_ROOT"; \
	$(TOFU) init

upgrade: terraform/upgrade

.PHONY: terraform/upgrade
terraform/upgrade: terraform/check-root ## Upgrade providers
	cd -P "./$$TF_ROOT"; \
	$(TOFU) init -upgrade

# Linting
lint: terraform/lint

.PHONY: terraform/lint
terraform/lint: terraform/check-root
	cd -P "./$$TF_ROOT"; \
	$(TOFU) fmt -check -recursive; \
	$(TFLINT) --recursive

validate: terraform/validate

.PHONY: terraform/validate
terraform/validate: terraform/check-root ## Validate infrastructure
	cd -P "./$$TF_ROOT"; \
	for file in *.tf *.tofu; do \
		if [[ -f $$file ]]; then exec $(TOFU) validate; fi; \
	done; \
	echo "No Terraform configuration in $$TF_ROOT" >&2; exit 1

audit: terraform/audit

.PHONY: terraform/audit
terraform/audit: terraform/trivy

.PHONY: terraform/trivy
terraform/trivy: terraform/check-root ## Scan infrastructure for misconfigurations
	cd -P "./$$TF_ROOT"; \
	$(TRIVY) config --misconfig-scanners terraform --exit-code 1 --skip-dirs .adbr .

# Cleaning
clean-all: terraform/clean-all

.PHONY: terraform/clean-all
terraform/clean-all: terraform/clean-plans terraform/clean-cache

.PHONY: terraform/clean-plans
terraform/clean-plans: terraform/check-root ## Remove saved plans and JSON summaries
	cd -P "./$$TF_ROOT"; \
	rm -f -- tfplan tfplan.json *.tfplan *.tfplan.json

.PHONY: terraform/clean-cache
terraform/clean-cache: terraform/check-root ## Remove local OpenTofu providers and modules
	cd -P "./$$TF_ROOT"; \
	rm -rf -- .terraform
