#!/usr/bin/env bats

load ../../../tests/language

setup_file() {
	mkdir "$BATS_FILE_TMPDIR/project"
	init_project "$BATS_FILE_TMPDIR/project" node
	use_fixture
	make depend
}

setup() {
	init_project "$BATS_TEST_TMPDIR" node
	ln -s "$BATS_FILE_TMPDIR/project/node_modules" node_modules
}

@test "Node passes project checks and rebuilds the greeting module" {
	# Given
	cd "$BATS_FILE_TMPDIR/project"
	check_project
	mkdir -p dist
	touch dist/stale.js

	# When
	make build
	run node -p 'require(process.argv[1])()' "./dist/message.js"

	# Then
	[[ ! -e dist/stale.js && $status == 0 && $output == hello ]]
}

@test "Node lint rejects unformatted source" {
	# Given
	use_fixture unformatted

	# When
	run make lint

	# Then
	[[ $status != 0 && $output == *message.js* ]]
}

@test "Node fmt fixes unformatted source" {
	# Given
	use_fixture unformatted

	# When
	make fmt

	# Then
	cmp message.js "$BATS_TEST_DIRNAME/../fixtures/valid/message.js"
}

@test "Node typecheck rejects an unknown string method" {
	# Given
	use_fixture type-error

	# When
	run make typecheck

	# Then
	[[ $status != 0 && $output == *message.js*missing* ]]
}

@test "Node test reports a wrong greeting" {
	# Given
	use_fixture failing-unit

	# When
	run make test

	# Then
	[[ $status != 0 && $output == *goodbye* ]]
}

@test "Node coverage fails below 80 percent" {
	# Given
	use_fixture low-coverage

	# When
	run make coverage

	# Then
	[[ $status != 0 && $output == *threshold*"80%"* ]]
}
