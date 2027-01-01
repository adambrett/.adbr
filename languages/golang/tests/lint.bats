#!/usr/bin/env bats

load ../../../tests/language

@test "Go lint checks formatting even behind an inactive build tag" {
	# Given
	use_fixture
	mkdir internal/optional
	printf '//go:build sqlite\n\npackage optional\n\nfunc   Extra(  )   {}\n' >internal/optional/sqlite.go
	cp internal/optional/sqlite.go original

	# When
	run make lint

	# Then
	[[ $status != 0 && $output == *sqlite.go* ]]
	cmp original internal/optional/sqlite.go
}

@test "Go fmt fixes files behind inactive build tags" {
	# Given
	use_fixture
	mkdir internal/optional
	printf '//go:build sqlite\n\npackage optional\n\nfunc   Extra(  )   {}\n' >internal/optional/sqlite.go

	# When
	make fmt

	# Then
	make lint
}

@test "Go lint rejects ungrouped imports without rewriting them" {
	# Given
	use_fixture
	local file=cmd/cli/hello/main.go
	sed -i.bak '/"fmt"/{n;d;}' "$file"
	gofmt -w "$file"
	cp "$file" original

	# When
	run make lint

	# Then
	[[ $status != 0 && $output == *main.go* ]]
	cmp "$file" original
}

@test "Go fmt separates project imports and leaves dependencies alone" {
	# Given
	use_fixture
	local file=cmd/cli/hello/main.go
	sed -i.bak '/"fmt"/{n;d;}' "$file"
	mkdir -p vendor/sample
	cp "$file" vendor/sample/main.go
	cp "$file" original

	# When
	make fmt

	# Then
	cmp "$file" "$BATS_TEST_DIRNAME/../fixtures/valid/$file"
	cmp vendor/sample/main.go original
}

@test "Go fmt groups third-party imports between standard and local packages" {
	# Given
	use_fixture
	cat >imports.go <<'GO'
package example

import (
	"example.org/fixture/internal/greeting"
	_ "github.com/example/plugin"
	"fmt"
	client "example.org/client"
)
GO

	# When
	make fmt

	# Then
	diff -u - imports.go <<'GO'
package example

import (
	"fmt"

	client "example.org/client"
	_ "github.com/example/plugin"

	"example.org/fixture/internal/greeting"
)
GO
}

@test "golangci-lint loads the managed config ahead of a local yml file" {
	# Given
	echo 'version: "2"' >.golangci.yml
	use_fixture
	sed -i.bak 's/+ name/+ string(name)/' internal/greeting/message.go

	# When
	run golangci-lint run

	# Then
	[[ $status != 0 && $output == *message.go*unconvert* ]]
}

@test "Go lint rejects unnecessary type conversions" {
	# Given
	echo 'version: "2"' >.golangci.yml
	use_fixture
	sed -i.bak 's/+ name/+ string(name)/' internal/greeting/message.go

	# When
	run make lint

	# Then
	[[ $status != 0 && $output == *message.go*unconvert* ]]
}

@test "Go lint catches an invalid format specifier" {
	# Given
	use_fixture lint-error

	# When
	run make lint

	# Then
	[[ $status != 0 && $output == *format.go* ]]
}

@test "Go lint rejects unused functions that pass vet" {
	# Given
	use_fixture
	echo 'func unused() {}' >>internal/greeting/message.go
	go vet ./...

	# When
	run make lint

	# Then
	[[ $status != 0 && $output == *message.go*unused* ]]
}

@test "Go lint checks integration and functional tests without executing them" {
	# Given
	use_fixture failing-functional
	make lint

	echo 'func unusedIntegration() {}' >>cmd/cli/hello/main_internal_test.go
	echo 'func unusedFunctional() {}' >>e2e/failure_test.go

	# When
	run make lint

	# Then
	[[ $status != 0 && $output == *unusedIntegration* && $output == *unusedFunctional* ]]
}

@test "Go lint includes project build tags" {
	# Given
	use_fixture
	echo 'GO_BUILD_TAGS := custom' >>Makefile
	printf '//go:build custom\n\npackage main\n\nfunc unusedCustom() {}\n' >cmd/cli/hello/custom.go

	# When
	run make lint

	# Then
	[[ $status != 0 && $output == *unusedCustom* ]]
}

@test "Go audit propagates scanner failures" {
	# Given
	use_fixture
	echo invalid >broken.go

	# When
	run make audit

	# Then
	[[ $status != 0 && $output == *broken.go* ]]
}

@test "Go lint rejects native assertions in tests and helpers" {
	# Given
	use_fixture
	cat >>internal/greeting/message_test.go <<'GO'

func TestNative(t *testing.T) {
	checkGreeting(t)
	t.Fatal("missing greeting")
}

func checkGreeting(tb testing.TB) {
	tb.Errorf("missing greeting")
}
GO

	# When
	run make lint

	# Then
	[[ $status != 0 && $output == *"t.Fatal"*forbidigo* ]]
	[[ $output == *"tb.Errorf"*forbidigo* ]]
}

@test "Go lint rejects reversed Testify arguments" {
	# Given
	use_fixture
	sed -i.bak 's/Equal(t, expected, message)/Equal(t, message, expected)/' internal/greeting/message_test.go

	# When
	run make lint

	# Then
	[[ $status != 0 && $output == *expected-actual*testifylint* ]]
}
