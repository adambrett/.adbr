#!/usr/bin/env bats

load ../../../test_helper.bash

@test "YAML lint accepts the empty gitignore created by setup" {
	# Given
	make adbr/setup

	# When
	run make lint-yaml

	# Then
	[[ $status == 0 ]]
}

@test "YAML lint honours existing gitignore rules after setup" {
	# Given
	echo ignored.yml >.gitignore
	echo 'invalid: [' >ignored.yml
	make adbr/setup

	# When
	run make lint-yaml

	# Then
	[[ $status == 0 ]]
}
