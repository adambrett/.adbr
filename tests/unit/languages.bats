#!/usr/bin/env bats

load ../test_helper.bash

setup() {
	unset ADBR_LANGUAGE_TESTS CI
	init_project "$BATS_TEST_TMPDIR"
	ln -s .adbr/.config .config
	cp -R .adbr/{Makefile,make} .
	# Resolve adbr's includes without discovering its installed languages.
	export MAKEFLAGS=--include-dir=.adbr
	mkdir -p tests/unit languages/{foo,bar,baz}/tests
	echo '@test "framework" { touch framework-ran; }' >tests/unit/framework.bats
	local language
	for language in foo bar baz; do
		touch "languages/$language/$language.mk"
		echo '@test "language" { touch ran; }' >"languages/$language/tests/example.bats"
	done
}

@test "make test discovers every language alongside the framework" {
	# Given the three language fixtures

	# When
	make test

	# Then
	[[ -f framework-ran && -f languages/baz/ran && -f languages/foo/ran && -f languages/bar/ran ]]
}

@test "a space-separated selection runs only those languages and the framework" {
	# Given the three language fixtures

	# When
	CI=true ADBR_LANGUAGE_TESTS="foo bar" make test

	# Then
	[[ -f framework-ran && -f languages/foo/ran && -f languages/bar/ran && ! -e languages/baz/ran ]]
}

@test "an empty selection runs only the framework" {
	# Given the three language fixtures

	# When
	ADBR_LANGUAGE_TESTS="" make test

	# Then
	[[ -f framework-ran && ! -e languages/foo/ran && ! -e languages/bar/ran && ! -e languages/baz/ran ]]
}

@test "an unknown language fails the test run" {
	# Given the three language fixtures

	# When
	run env ADBR_LANGUAGE_TESTS=missing make test

	# Then
	[[ $status != 0 && $output == *missing* ]]
}

@test "a failing language suite fails make test" {
	# Given
	echo '@test "broken" { false; }' >languages/foo/tests/example.bats

	# When
	run env ADBR_LANGUAGE_TESTS="foo bar" make test

	# Then
	[[ $status != 0 && $output == *broken* ]]
}

@test "language discovery reports one name per language directory" {
	# Given
	touch languages/foo/helpers.mk
	mkdir languages/shared

	# When
	run make print-ADBR_LANGUAGES

	# Then
	[[ $status == 0 && $output == 'ADBR_LANGUAGES = bar baz foo' ]]
}

@test "CI runs only the framework by default" {
	# Given
	export CI=true

	# When
	make test

	# Then
	[[ -f framework-ran && ! -e languages/foo/ran && ! -e languages/bar/ran && ! -e languages/baz/ran ]]
}

@test "CI=false runs every suite" {
	# Given
	export CI=false

	# When
	make test

	# Then
	[[ -f framework-ran && -f languages/baz/ran && -f languages/foo/ran && -f languages/bar/ran ]]
}
