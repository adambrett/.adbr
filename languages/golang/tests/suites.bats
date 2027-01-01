#!/usr/bin/env bats

load ../../../tests/language

@test "Go test propagates unit failures" {
	# Given
	use_fixture failing-unit

	# When
	run make test

	# Then
	[[ $status != 0 && $output == *"unit failure"* ]]
}

@test "Go propagates tagged integration failures even with no unit tests" {
	# Given
	use_fixture failing-integration
	mv internal/greeting/message_test.go message_test.bak

	# When
	make unit-tests
	run make test

	# Then
	[[ $status != 0 && $output == *"wrong greeting"* ]]
}

@test "Go runs functional tests only on request" {
	# Given
	use_fixture failing-functional
	make test

	# When
	run make functional-tests

	# Then
	[[ $status != 0 && $output == *"functional failure"* ]]
}

@test "Go coverage counts untested code in files with spaces" {
	# Given
	use_fixture low-coverage

	# When
	run make coverage

	# Then
	[[ $status != 0 && $output == *"80%"* && $output == *"unused code.go"* ]]
}

@test "Go respects the project's node_modules exclusion in unit tests and coverage" {
	# Given
	use_fixture
	local fixtures="$BATS_TEST_DIRNAME/../fixtures"
	mkdir -p node_modules/example
	cp -R "$fixtures/failing-unit/internal/greeting/." node_modules/example/
	cp -R "$fixtures/low-coverage/internal/greeting/." node_modules/example/
	go mod edit -ignore=./node_modules

	# When
	make unit-tests coverage

	# Then
	[[ -s cover.out && $(<cover.out) != *node_modules* ]]
}

@test "Go reruns integration and functional tests when external state changes" {
	# Given
	use_fixture
	export SERVICE_STATUS="$BATS_FILE_TMPDIR/status"
	mkdir e2e
	cp "$BATS_TEST_DIRNAME/../fixtures/external/status_test.go" cmd/cli/hello/
	cp "$BATS_TEST_DIRNAME/../fixtures/external/status_test.go" e2e/
	local suite
	for suite in integration functional; do
		echo ready >"$SERVICE_STATUS"
		make "$suite-tests"

		# When
		echo unavailable >"$SERVICE_STATUS"
		run make "$suite-tests"

		# Then
		[[ $status != 0 && $output == *unavailable* ]]
	done
}
