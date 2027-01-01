#!/usr/bin/env bats

@test "greets from the executable" {
	# Given
	local name=Adam

	# When
	run "$BATS_TEST_DIRNAME/../../greeting.sh" "$name"

	# Then
	[[ $status == 0 && $output == 'Hello Adam' ]]
}
