#!/usr/bin/env bats

load ../test_helper.bash

@test "setup installs only the selected toolchains and shared settings" {
	# Given
	use_fixture_languages
	select_languages foo

	# When
	make adbr/setup

	# Then
	[[ -L .editorconfig && .editorconfig -ef .adbr/languages/shared/dot-editorconfig ]]
	local links=(.config/mise/conf.d/*.toml)
	[[ ${#links[@]} == 2 ]]
	[[ -f .config/mise/conf.d/10-adbr-foo.toml ]]
	[[ ! -e foo.mk && ! -e fixtures && ! -e tests ]]
}

@test "two language includes expose the shared commands once" {
	# Given
	use_fixture_languages
	select_languages foo bar

	# When
	run make help

	# Then
	[[ $status == 0 && $output == *foo/lint* && $output == *bar/test* ]]
	local setups updates
	setups=$(grep -c '^adbr/setup ' <<<"$output")
	updates=$(grep -c '^adbr/update ' <<<"$output")
	[[ $setups == 1 && $updates == 1 ]]
	[[ $output != *adbr/setup/* ]]
}

prepare_lint_files() {
	touch .gitignore
	mkdir foo_modules bar_modules
	for dir in foo_modules bar_modules; do
		echo '#invalid' >"$dir/page.md"
		echo 'invalid: [' >"$dir/file.yml"
		echo receive | sed 's/ei/ie/' >"$dir/file.txt"
	done
	echo 'include .adbr/tests/fixtures/foo.mk' >>Makefile
}

@test "shared linters skip dependencies only for selected languages" {
	# Given
	prepare_lint_files
	local target

	for target in lint-markdown lint-yaml lint-spelling; do
		# When
		run make "$target"

		# Then
		[[ $status != 0 && $output == *bar_modules* && $output != *foo_modules* ]]
	done
}

@test "shared linters stop when a language rejects its exclusions" {
	# Given
	echo 'include .adbr/tests/fixtures/foo.mk' >>Makefile
	touch invalid-root
	local target
	for target in lint-markdown lint-yaml lint-spelling lint-secrets; do
		# When
		run make "$target"

		# Then
		[[ $status != 0 && $output == *"Invalid Foo root"* ]]
	done
}

@test "shared linters combine exclusions from both languages" {
	# Given
	prepare_lint_files
	echo 'include .adbr/tests/fixtures/bar.mk' >>Makefile

	# When
	run make lint-markdown lint-yaml lint-spelling

	# Then
	[[ $status == 0 ]]
}

@test "shared linters skip individual files without ignoring their neighbours" {
	# Given
	touch .gitignore
	mkdir generated
	echo '#invalid' >generated/page.md
	echo 'invalid: [' >generated/config.yaml
	echo receive | sed 's/ei/ie/' >generated/word.txt
	echo 'ADBR_LINT_EXCLUDES += generated/page.md generated/config.yaml generated/word.txt' >>Makefile

	# When
	make lint-yaml lint-markdown lint-spelling
	cp generated/config.yaml generated/other.yaml
	run make lint-yaml

	# Then
	[[ $status != 0 && $output == *other.yaml* && $output != *config.yaml* ]]
}

@test "shared linters accept explicit recursive globs alongside root paths" {
	# Given
	prepare_lint_files
	mkdir -p apps/site
	mv bar_modules apps/site/
	echo 'ADBR_LINT_EXCLUDES += **/bar_modules/**' >>Makefile

	# When
	run make lint-yaml lint-markdown lint-spelling

	# Then
	[[ $status == 0 ]]
}

@test "shared linters still check nested directories with dependency names" {
	# Given
	prepare_lint_files
	echo 'include .adbr/tests/fixtures/bar.mk' >>Makefile
	local target
	mkdir docs
	mv foo_modules docs/
	for target in lint-markdown lint-yaml lint-spelling; do
		# When
		run make "$target"

		# Then
		[[ $status != 0 && $output == *docs/foo_modules* ]]
	done
}
