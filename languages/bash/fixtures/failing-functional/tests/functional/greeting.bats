#!/usr/bin/env bats

@test "greets a guest by default" {
	# Given no name argument

	# When
	run "$BATS_TEST_DIRNAME/../../greeting.sh"

	# Then
	[[ $status == 0 && $output == 'Hello guest' ]]
}
