#!/usr/bin/env bats

load ../../../tests/language

@test "Node requires a unit test script" {
	# Given
	echo '{}' >package.json

	# When
	run make test

	# Then
	[[ $status != 0 && $output == *'test:unit'* ]]
}

@test "Node requires a coverage script" {
	# Given
	echo '{}' >package.json

	# When
	run make coverage

	# Then
	[[ $status != 0 && $output == *'test:coverage'* ]]
}

@test "Node skips missing optional scripts" {
	# Given
	echo '{}' >package.json

	# When
	run make integration-tests functional-tests

	# Then
	[[ $status == 0 ]]
}

@test "Node propagates a failing integration script" {
	# Given
	echo '{"scripts":{"test:unit":"touch unit","test:integration":"touch integration && exit 1"}}' >package.json

	# When
	run make test

	# Then
	[[ $status != 0 && -f unit && -f integration ]]
}

@test "Node test skips end-to-end tests" {
	# Given
	echo '{"scripts":{"test:unit":"true","test:e2e":"touch functional && exit 1"}}' >package.json

	# When
	make test

	# Then
	[[ ! -e functional ]]
}

@test "Node functional-tests runs end-to-end tests" {
	# Given
	echo '{"scripts":{"test:unit":"true","test:e2e":"touch functional && exit 1"}}' >package.json

	# When
	run make functional-tests

	# Then
	[[ $status != 0 && -f functional ]]
}
