# Applications
STOW ?= stow

# Helpers
.PHONY: adbr/setup/links
adbr/setup/links: adbr/setup/validate
	# Stow can replace dangling links into its own packages.
	for package in shared ${ADBR_LANGUAGES}; do \
		dir=.adbr/languages/$$package; \
		for file in "$$dir"/dot-* "$$dir"/.config/mise/conf.d/*.toml; do \
			[[ -f "$$file" ]] || continue; \
			link=$${file#"$$dir"/}; \
			link=$${link/#dot-/.}; \
			if [[ -L "$$link" && ! -e "$$link" ]]; then echo "Dangling link $$link" >&2; exit 1; fi; \
		done; \
	done
	# Ignore user and project .stowrc options such as --adopt.
	cd .adbr/languages && HOME="$$PWD" $(STOW) --dir=. --target="$$OLDPWD" --no-folding --dotfiles \
		--ignore='^(?!\.config(/|$$)|dot-).*' --ignore='(\.bak|~)$$' \
		-D */ -S shared ${ADBR_LANGUAGES}
