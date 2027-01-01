#!/usr/bin/env bats

load ../../../tests/language

@test "Expo runs Maestro only for explicit functional tests" {
	# Given
	mkdir .maestro
	touch .maestro/check.yaml
	echo '{"scripts":{"test:unit":"true"}}' >package.json

	# When
	make MAESTRO=false test
	run make MAESTRO=false functional-tests

	# Then
	[[ $status != 0 ]]
}

@test "Expo requires a unit test script" {
	# Given
	echo '{}' >package.json

	# When
	run make test

	# Then
	[[ $status != 0 && $output == *'test:unit'* ]]
}

@test "Expo requires a coverage script" {
	# Given
	echo '{}' >package.json

	# When
	run make coverage

	# Then
	[[ $status != 0 && $output == *'test:coverage'* ]]
}

@test "Expo skips missing optional scripts" {
	# Given
	echo '{}' >package.json

	# When
	run make integration-tests functional-tests

	# Then
	[[ $status == 0 ]]
}

@test "Expo propagates a failing integration script" {
	# Given
	echo '{"scripts":{"test:unit":"touch unit","test:integration":"touch integration && exit 1"}}' >package.json

	# When
	run make test

	# Then
	[[ $status != 0 && -f unit && -f integration ]]
}
