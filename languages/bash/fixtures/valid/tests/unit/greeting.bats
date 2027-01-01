#!/usr/bin/env bats

setup() {
	# shellcheck source=/dev/null
	source "$BATS_TEST_DIRNAME/../../greeting.sh"
}

@test "greets the caller" {
	# Given
	local name=Adam

	# When
	run main "$name"

	# Then
	[[ $status == 0 && $output == 'Hello Adam' ]]
}
