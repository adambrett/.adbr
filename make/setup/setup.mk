# Applications
GIT ?= git

# Helpers
.NOTPARALLEL: adbr/setup
.PHONY: adbr/setup
adbr/setup: adbr/setup/links adbr/setup/workflow adbr/setup/renovate ## Configure the project
	touch .gitignore

.PHONY: adbr/update
adbr/update: ## Update the adbr submodule and refresh project settings
	$(GIT) submodule update --init --recursive --remote -- .adbr
	$(MAKE) adbr/setup

# Check all destinations before setup writes anything.
.PHONY: adbr/setup/validate
adbr/setup/validate:
	for dir in .config .config/mise .config/mise/conf.d .github .github/workflows; do \
		[[ ! -L "$$dir" && ( ! -e "$$dir" || -d "$$dir" ) ]] || { echo "Unsafe directory $$dir" >&2; exit 1; }; \
	done
	for file in .gitignore .github/workflows/build.yml renovate.json; do \
		[[ ! -L "$$file" && ( ! -e "$$file" || -f "$$file" ) ]] || { echo "Unsafe file $$file" >&2; exit 1; }; \
	done
