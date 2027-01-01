#!/usr/bin/env bats

load ../../../tests/language

@test "Go passes project checks and builds a working command" {
	# Given
	use_fixture
	make depend
	check_project

	# When
	make build
	run "./bin/hello"

	# Then
	[[ $status == 0 && $output == "hello world" && -s "./cover.out" ]]
}

@test "Go rejects duplicate command names" {
	# Given
	use_fixture duplicate-command

	# When
	run make build

	# Then
	[[ $status != 0 && $output == *hello* ]]
}

@test "Go rejects duplicate names while cross-compiling" {
	# Given
	use_fixture duplicate-command

	# When
	run env GOBIN="$PWD/bin" GOOS=windows GOARCH=amd64 CGO_ENABLED=0 make build

	# Then
	[[ $status != 0 && $output == *hello.exe* ]]
}

@test "Go rebuilds only current commands for the requested platform" {
	# Given
	use_fixture
	make build
	mv cmd/cli/hello cmd/cli/renamed

	# When
	GOOS=windows GOARCH=amd64 CGO_ENABLED=0 make build

	# Then
	[[ -s bin/renamed.exe && ! -e bin/hello ]]
}

@test "Go tests and builds a library without commands" {
	# Given
	use_fixture
	make build
	[[ -x bin/hello ]]
	mv cmd .commands

	# When
	make test build

	# Then
	[[ ! -e bin/hello ]]
}

@test "Go includes project build tags alongside the framework tags" {
	# Given
	use_fixture
	echo 'GO_BUILD_TAGS := custom' >>Makefile
	printf '//go:build custom\n\n' >cmd/cli/hello/main.go
	cat "$BATS_TEST_DIRNAME/../fixtures/valid/cmd/cli/hello/main.go" >>cmd/cli/hello/main.go

	# When
	make test coverage build

	# Then
	run ./bin/hello
	[[ $status == 0 && $output == "hello world" ]]
}

@test "Go rejects invalid module metadata during dependency resolution" {
	# Given
	use_fixture
	echo invalid >go.mod

	# When
	run make depend

	# Then
	[[ $status != 0 && $output == *go.mod* ]]
}

@test "Go upgrade refreshes vendored test dependencies and leaves the project buildable" {
	# Given
	use_fixture
	export GOMODCACHE="$BATS_FILE_TMPDIR/modules" GOFLAGS=-modcacherw
	go mod download all
	local expected
	expected=$(go list -m github.com/stretchr/testify)
	go mod edit -require=github.com/stretchr/testify@v1.10.0
	go mod tidy
	make golang/vendor

	# When
	GOPROXY="file://$GOMODCACHE/cache/download" make upgrade

	# Then
	run go list -m github.com/stretchr/testify
	[[ $status == 0 && $output == "$expected" ]]
	go mod tidy -diff
	make test build
	[[ -x bin/hello ]]
}

@test "Go build refuses a symlinked bin directory" {
	# Given
	mkdir cmd elsewhere
	ln -s elsewhere bin

	# When
	run make build

	# Then
	[[ $status != 0 && -L bin ]]
}

@test "Go clean removes binaries and the coverage profile" {
	# Given
	mkdir bin
	touch bin/program cover.out .env

	# When
	make clean

	# Then
	[[ ! -e bin && ! -e cover.out && -f .env ]]
}
