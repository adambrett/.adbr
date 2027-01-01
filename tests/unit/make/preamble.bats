#!/usr/bin/env bats

load ../../test_helper.bash

@test "recipes use Bash from PATH with strict shell options" {
	# Given
	local shell
	shell=$(command -v bash)
	ln -s "$shell" bash
	cat >>Makefile <<'MAKE'
probe:
	[[ "$$BASH" == "$$PWD/bash" && $$- == *e* && $$- == *u* && -o pipefail ]]
MAKE

	# When
	PATH="$PWD:$PATH" run make probe

	# Then
	[[ $status == 0 ]]
}

@test "help lists only documented targets from the selected languages" {
	# Given
	echo 'include .adbr/tests/fixtures/foo.mk' >>Makefile

	# When
	run make help

	# Then
	[[ $status == 0 && $output == *foo/lint*'Lint Foo'* ]]
	[[ $output != *foo/test* && $output != *bar/test* ]]
}

@test "help lists documented project pattern rules" {
	# Given
	echo 'run-%: ## Run an example' >>Makefile

	# When
	run make help

	# Then
	[[ $status == 0 && $output == *'run-%'*'Run an example'* ]]
	[[ $output != *'print-%'* ]]
}
