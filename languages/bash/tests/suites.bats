#!/usr/bin/env bats

load ../../../tests/language

@test "The Bash project passes all supported stages" {
	# Given
	use_fixture
	make depend

	# When
	check_project

	# Then the shared build target succeeds
	make build
}

@test "Bash test propagates failing units" {
	# Given
	use_fixture failing-unit

	# When
	run make test

	# Then
	[[ $status != 0 && $output == *"greets the caller"* ]]
}

@test "Bash test propagates failing integration tests after units pass" {
	# Given
	use_fixture failing-integration
	make unit-tests

	# When
	run make test

	# Then
	[[ $status != 0 && $output == *"greets from the executable"* ]]
}

@test "Bash functional failures only surface on request" {
	# Given
	use_fixture failing-functional
	make test

	# When
	run make functional-tests

	# Then
	[[ $status != 0 && $output == *"greets a guest by default"* ]]
}

@test "Bash propagates the Bats error for a missing unit directory" {
	# Given
	mkdir -p tests
	cp -R .adbr/languages/bash/fixtures/valid/tests/integration tests/

	# When
	run make unit-tests

	# Then
	[[ $status != 0 && $output == *'tests/unit'* ]]
}

@test "Bash skips missing optional suites" {
	# Given a project without optional suites

	# When
	run make BATS=false integration-tests functional-tests

	# Then
	[[ $status == 0 ]]
}

@test "Bash test runs only project unit and integration suites" {
	# Given
	cp -R .adbr/languages/bash/fixtures/valid/. .
	unlink .adbr
	mkdir -p .adbr/tests/unit node_modules/tests/unit tests/functional
	cp -R "$BATS_TEST_DIRNAME/../../.."/{make,languages} .adbr/
	echo '

@test "outside" { false; }' >outside.bats
	cp outside.bats .adbr/tests/unit/
	cp outside.bats node_modules/tests/unit/
	cp outside.bats tests/functional/

	# When
	run make test

	# Then
	[[ $status == 0 && $output == *'ok 1 greets the caller'* && $output == *'ok 1 greets from the executable'* ]]
}

@test "Bash unit tests only run tests/unit recursively" {
	# Given
	mkdir -p 'tests/unit/my scripts' tests/integration
	echo '

@test "unit" { true; }' >'tests/unit/my scripts/check.bats'
	echo '

@test "integration" { false; }' >tests/integration/check.bats

	# When
	run make unit-tests

	# Then
	[[ $status == 0 && $output == *'ok 1 unit'* ]]
}

@test "Bash integration tests only run tests/integration recursively" {
	# Given
	mkdir -p tests/unit tests/integration/nested
	echo '

@test "unit" { false; }' >tests/unit/check.bats
	echo '

@test "integration" { true; }' >tests/integration/nested/check.bats

	# When
	run make integration-tests

	# Then
	[[ $status == 0 && $output == *'ok 1 integration'* ]]
}

@test "Bash reports failures from nested functional tests" {
	# Given
	mkdir -p tests/functional/nested
	echo '

@test "outside" { false; }' >outside.bats
	echo '

@test "failure" { false; }' >tests/functional/nested/broken.bats

	# When
	run make functional-tests

	# Then
	[[ $status != 0 && $output == *'not ok 1 failure'* && $output != *outside* ]]
}

@test "Bash ignores unrelated files in optional test directories" {
	# Given
	use_fixture
	mv tests/integration tests/saved
	mkdir tests/integration tests/functional
	touch tests/integration/other.test tests/functional/other.test

	# When
	run make test functional-tests

	# Then
	[[ $status == 0 ]]
}
