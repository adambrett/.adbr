#!/usr/bin/env bats

load ../../../test_helper.bash

# Assemble a fake token only in the disposable project.
readonly token=ghp_'5SfzU2rfP01MbX7QJtBsCUKEVkl1F7c7Ry1X'

write_secret() {
	printf 'github_token=%s\n' "$token" >"$1"
}

@test "lint identifies the file without printing the synthetic token" {
	# Given
	touch .gitignore
	write_secret .env

	# When
	run make lint

	# Then
	[[ $status != 0 && $output == *'.env'* ]]
	[[ $output != *"$token"* ]]
}

@test "secret scanning ignores Git objects left after unstaging a file" {
	# Given
	write_secret .env
	git add --force .env
	git rm --quiet --force .env

	# When
	run make lint-secrets

	# Then
	[[ $status == 0 ]]
}

@test "secret scanning skips the dependency directories of selected languages" {
	# Given
	echo 'include .adbr/tests/fixtures/foo.mk' >>Makefile
	mkdir foo_modules
	write_secret foo_modules/example.env

	# When
	run make lint-secrets

	# Then
	[[ $status == 0 ]]
}

@test "secret scanning checks nested directories with dependency names" {
	# Given
	echo 'include .adbr/tests/fixtures/foo.mk' >>Makefile
	mkdir -p docs/foo_modules
	write_secret docs/foo_modules/example.env

	# When
	run make lint-secrets

	# Then
	[[ $status != 0 && $output == *docs/foo_modules/example.env* ]]
}

@test "secret scanning checks lint-excluded files but skips nested Node dependencies" {
	# Given
	select_languages node
	mkdir -p packages/lib/node_modules
	write_secret packages/lib/node_modules/example.env
	write_secret pnpm-lock.yaml

	# When
	run make lint-secrets

	# Then
	[[ $status != 0 && $output == *pnpm-lock.yaml* && $output != *example.env* ]]
}

@test "lint and secret exclusions are independent" {
	# Given
	echo 'ADBR_LINT_EXCLUDES += generated/**' >>Makefile
	echo 'ADBR_SECRET_EXCLUDES += third_party' >>Makefile
	mkdir generated third_party
	write_secret generated/checked.env
	write_secret third_party/skipped.env
	echo 'invalid: [' >third_party/checked.yaml
	touch .gitignore

	# When
	run make lint-secrets

	# Then
	[[ $status != 0 && $output == *checked.env* && $output != *skipped.env* ]]
	run make lint-yaml
	[[ $status != 0 && $output == *checked.yaml* ]]
}
