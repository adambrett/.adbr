#!/usr/bin/env bats

load ../../../tests/language

@test "Python passes the project checks" {
	# Given
	use_fixture
	make depend

	# When
	check_project

	# Then
	[[ -s .coverage ]]
}

@test "Python lint rejects unformatted source" {
	# Given
	use_fixture unformatted
	make depend

	# When
	run make lint

	# Then
	[[ $status != 0 && $output == *format.py* ]]
}

@test "Python fmt produces source that passes lint" {
	# Given
	use_fixture unformatted
	make depend

	# When
	make fmt

	# Then
	make lint
}

@test "Python typecheck rejects an invalid assignment" {
	# Given
	use_fixture type-error
	make depend

	# When
	run make typecheck

	# Then
	[[ $status != 0 && $output == *count.py* ]]
}

@test "Python test propagates unit failures" {
	# Given
	use_fixture failing-unit
	make depend

	# When
	run make test

	# Then
	[[ $status != 0 && $output == *"unit failure"* ]]
}

@test "Python test propagates integration failures" {
	# Given
	use_fixture failing-integration
	make depend

	# When
	run make test

	# Then
	[[ $status != 0 && $output == *"integration failure"* ]]
}

@test "Python runs functional tests only on request" {
	# Given
	use_fixture failing-functional
	make depend test coverage

	# When
	run make functional-tests

	# Then
	[[ $status != 0 && $output == *"functional failure"* ]]
}

@test "Python coverage excludes functional tests" {
	# Given
	use_fixture
	mv tests/integration tests/functional
	make depend test functional-tests

	# When
	run make coverage

	# Then
	[[ $status != 0 && $output == *"80%"* ]]
}

@test "Python coverage counts untested modules in namespace packages" {
	# Given
	use_fixture low-coverage
	printf '\n[tool.coverage.report]\nomit = ["*/unused.py"]\n' >>pyproject.toml
	make depend

	# When
	run make coverage

	# Then
	[[ $status != 0 && $output == *unused.py* && $output == *"80%"* ]]
}

@test "Python skips absent optional test suites" {
	# Given a project without optional suites

	# When
	run make UV=false integration-tests functional-tests

	# Then
	[[ $status == 0 ]]
}

@test "Python ignores unrelated files in optional test directories" {
	# Given
	use_fixture
	make depend
	mv tests/integration tests/saved
	mkdir tests/integration tests/functional
	touch tests/integration/other.test tests/functional/other.test

	# When
	run make test functional-tests

	# Then
	[[ $status == 0 ]]
}

@test "Python checks vendor unless the project excludes it" {
	# Given
	use_fixture
	make depend
	mkdir vendor
	echo 'count:int="invalid"' >vendor/example.py

	# When
	run make python/typecheck

	# Then
	[[ $status != 0 && $output == *vendor/example.py* ]]
}

@test "Python skips dependency directories registered by later includes and the project" {
	# Given
	use_fixture
	make depend
	select_languages python golang
	echo 'ADBR_LINT_EXCLUDES += generated' >>Makefile
	mkdir -p vendor generated src/vendor
	echo 'count:int="invalid"' >vendor/example.py
	echo 'count:int="invalid"' >generated/example.py
	echo 'count=1' >src/vendor/example.py

	# When
	make python/fmt python/lint python/typecheck

	# Then
	grep -Fxq 'count = 1' src/vendor/example.py
	grep -Fxq 'count:int="invalid"' vendor/example.py
	grep -Fxq 'count:int="invalid"' generated/example.py
}

@test "Python validates shared exclusions before formatting, linting or checking types" {
	# Given
	select_languages python terraform
	echo 'TF_ROOT := ../outside' >>Makefile

	# When
	local target
	for target in python/fmt python/lint python/typecheck; do
		run make "$target"

		# Then
		[[ $status != 0 && $output == *'TF_ROOT must be'* ]]
	done
}
