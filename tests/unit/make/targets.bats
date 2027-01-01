#!/usr/bin/env bats

load ../../test_helper.bash

use_fixtures() {
	echo 'include .adbr/tests/fixtures/foo.mk' >>Makefile
	echo 'include .adbr/tests/fixtures/bar.mk' >>Makefile
	export TYPOS=true CHECKMAKE=true RUMDL=true TRUFFLEHOG=true YAML_LINT=true
}

@test "parallel all waits for installation before lint and tests" {
	# Given
	use_fixtures

	# When
	make -j4 --shuffle=reverse all

	# Then
	[[ -f lint-started && -f foo-tested && -f bar-tested ]]
	[[ ! -e built && ! -e functional ]]
}

@test "a failed installation stops parallel all" {
	# Given
	use_fixtures
	touch fail-install

	# When
	run make -j4 --shuffle=reverse all

	# Then
	[[ $status != 0 && ! -e lint-started && ! -e foo-tested && ! -e bar-tested ]]
}

@test "a single language target runs in isolation" {
	# Given
	use_fixtures

	# When
	make bar/test

	# Then
	[[ -e bar-tested && ! -e foo-tested && ! -e installed ]]
}

@test "shared stages run only supported work even with a file named build" {
	# Given
	use_fixtures
	touch build

	# When
	make build typecheck validate audit
	run make bar/build

	# Then
	[[ -f built && $status != 0 ]]
}

@test "shared coverage fails when either language falls below its threshold" {
	# Given
	use_fixtures
	make coverage
	for language in foo bar; do
		touch "low-$language"

		# When
		run make coverage

		# Then
		[[ $status != 0 ]]
		rm "low-$language"
	done
}

@test "clean removes outputs from both languages and keeps caches" {
	# Given
	use_fixtures
	touch foo-output bar-output bar-cache

	# When
	make -j4 clean

	# Then
	[[ ! -e foo-output && ! -e bar-output && -f bar-cache ]]
}

@test "clean-all removes outputs and caches from both languages" {
	# Given
	use_fixtures
	touch foo-output bar-output bar-cache

	# When
	make -j4 clean-all

	# Then
	[[ ! -e foo-output && ! -e bar-output && ! -e bar-cache ]]
}
