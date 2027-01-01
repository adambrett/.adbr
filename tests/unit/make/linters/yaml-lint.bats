#!/usr/bin/env bats

load ../../../test_helper.bash

@test "YAML lint uses the shared config even with a local override" {
	# Given
	touch .gitignore
	printf '%s\n' '---' 'extends: default' 'ignore: visible.yml' >.yamllint
	echo 'invalid: [' >visible.yml

	# When
	run make lint-yaml

	# Then
	[[ $status != 0 && $output == *visible.yml* ]]
}

@test "YAML lint skips the adbr checkout" {
	# Given
	unlink .adbr
	mkdir .adbr
	cp -R "$BATS_TEST_DIRNAME/../../../.."/{make,languages,.yamllint} .adbr/
	touch .gitignore
	echo 'invalid: [' >.adbr/file.yml

	# When
	run make lint-yaml

	# Then
	[[ $status == 0 ]]
}

@test "YAML lint respects Git ignores" {
	# Given
	mkdir ignored
	echo ignored/ >.gitignore
	echo 'invalid: [' >ignored/file.yml

	# When
	run make lint-yaml

	# Then
	[[ $status == 0 ]]
}

@test "YAML lint checks visible build output" {
	# Given
	mkdir build
	touch .gitignore
	echo 'invalid: [' >build/file.yml

	# When
	run make lint-yaml

	# Then
	[[ $status != 0 && $output == *build/file.yml* ]]
}
