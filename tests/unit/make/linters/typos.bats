#!/usr/bin/env bats

load ../../../test_helper.bash

@test "spelling honours project corrections" {
	# Given
	echo 'adbr greeting' >README.md
	printf '%s\n' '[default.extend-words]' 'greeting = "welcome"' >typos.toml

	# When
	run make lint-spelling

	# Then
	[[ $status != 0 && $output == *greeting*welcome* ]]
}

@test "setup preserves the project spelling config" {
	# Given
	echo '[default.extend-words]' >typos.toml

	# When
	make adbr/setup

	# Then
	[[ $(<typos.toml) == '[default.extend-words]' ]]
}

@test "spelling skips Git metadata, ignored files and the adbr checkout" {
	# Given
	unlink .adbr
	mkdir .adbr
	cp -R "$BATS_TEST_DIRNAME/../../../.."/make .adbr/
	echo ignored.md >.gitignore
	echo receive | sed 's/ei/ie/' >.git/COMMIT_EDITMSG
	cp .git/COMMIT_EDITMSG .adbr/file.md
	cp .git/COMMIT_EDITMSG ignored.md

	# When
	run make lint-spelling

	# Then
	[[ $status == 0 ]]
}

@test "spelling checks workflows under the hidden GitHub directory" {
	# Given
	mkdir -p .github/workflows
	echo receive | sed 's/ei/ie/' >.github/workflows/build.yml

	# When
	run make lint-spelling

	# Then
	[[ $status != 0 && $output == *'.github/workflows/build.yml'* ]]
}
