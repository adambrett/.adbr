---
title: Go
weight: 12
group: Language guides
---

The Go Makefile builds packages and commands in the same Go module.
It runs the unit and integration tests with the race detector enabled
and checks the combined coverage against an 80% minimum.

[Add .adbr](installation.md#adding-adbr) to an empty Git repository,
save the following include in `Makefile` and [set up the Go tools](installation.md#setting-up-the-project).

```makefile
include .adbr/languages/golang/golang.mk
```

## Your first package

Create a Go module at the repository root. The module path
(`example.org/hello` here) doubles as the import path for the greeting
package. For a project with a `go.mod`, skip this step and use its
module path in the imports below.

```sh
go mod init example.org/hello
```

Create `doc.go` with the package description.

```go
// Package hello provides a greeting.
package hello
```

Define the greeting in `greeting.go`.

```go
package hello

// Greeting greets the named caller.
func Greeting(name string) string {
	return "Hello " + name
}
```

Add a test in `greeting_test.go`.

```go
package hello_test

import (
	"testing"

	"github.com/stretchr/testify/require"

	"example.org/hello"
)

func TestGreeting_ReturnsName(t *testing.T) {
	require.Equal(t, "Hello Sam", hello.Greeting("Sam"))
}
```

The `require.Equal` assertion compares the greeting with the expected
string. For assertions, the supplied golangci-lint configuration
requires Testify's `assert` or `require` in place of `Error`, `Errorf`,
`Fatal`, `Fatalf`, `Fail` and `FailNow`.

Before linting for the first time, run `make golang/tidy` so that
`go mod tidy` records the Testify dependency in `go.mod` and `go.sum`.

> `make build` clears `bin/` even when the project contains no
> commands. Move any scripts or other files out of that directory
> before building.

```sh
make golang/tidy
make fmt
make all
make coverage
make build
```

Check the total near the end of the coverage report.

```text
Total test coverage: 100% (1/1)
```

One test gives 100% coverage because the library contains a single
statement. Although `make build` compiles the library, there's no
executable until the module contains a command.

Commit `go.mod` and `go.sum` with the source so that future builds use
the same version of Testify.

## Adding a command

The Go build looks for commands in separate directories under
`cmd/`. To add a command named `welcome`, create `cmd/welcome/`
at the repository root and save the following description in
`cmd/welcome/doc.go`.

```go
// Command welcome prints a greeting.
package main
```

In the same directory, create `main.go`. Pass the output destination
to `run` so the command can write to the terminal and the test can
read the greeting from a buffer.

```go
package main

import (
	"fmt"
	"io"
	"os"

	"example.org/hello"
)

func main() {
	os.Exit(run(os.Stdout))
}

func run(w io.Writer) int {
	if _, err := fmt.Fprintln(w, hello.Greeting("Sam")); err != nil {
		return 1
	}

	return 0
}
```

Build and run the command from the repository root.

```console
$ make golang/build
$ ./bin/welcome
Hello Sam
```

The build names each executable after its directory, so
`cmd/welcome/` produces `bin/welcome`.

### Grouping commands

For projects with several commands, use subdirectories of `cmd/`
to group related executables. The group names are optional.

| Purpose | Source directory | Executable |
| --- | --- | --- |
| Print a greeting on the command line | `cmd/cli/welcome/` | `bin/welcome` |
| Serve greetings over HTTP | `cmd/services/api/` | `bin/api` |
| Import greetings from a CSV file | `cmd/tools/import-greetings/` | `bin/import-greetings` |
| Edit greetings in a desktop app | `cmd/gui/editor/` | `bin/editor` |

Since `make golang/build` finds `main` packages throughout `cmd/`,
both `cmd/welcome/` and `cmd/cli/welcome/` produce `bin/welcome`.
The following examples use `cmd/welcome/`.

- Give each command a unique name. If both `cmd/cli/welcome/` and
  `cmd/tools/welcome/` exist, the build fails because both would
  write to `bin/welcome`. The check ignores case.
- Keep code private to the application in `internal/` and reusable
  packages intended for other projects in `pkg/`.
- Reserve `bin/` for generated files. Rebuilding after a rename
  or deletion removes the old executable.

## Tests and coverage

The coverage report includes the command as well as the library.
With only the library test, `make coverage` reports the following
total.

```text
Total test coverage: 20.0% (1/5)
```

The library test covers the single statement in `Greeting`, leaving
the four statements in `cmd/welcome/main.go` untested.

To test `run` directly, create `cmd/welcome/main_internal_test.go`
with the following integration tests. Both belong to `package main`.

```go
//go:build integration

package main

import (
	"bytes"
	"io"
	"testing"

	"github.com/stretchr/testify/require"
)

func TestRun_PrintsGreeting(t *testing.T) {
	// Given
	var output bytes.Buffer

	// When
	status := run(&output)

	// Then
	require.Equal(t, 0, status)
	require.Equal(t, "Hello Sam\n", output.String())
}

func TestRun_WriteFails(t *testing.T) {
	// Given
	reader, output := io.Pipe()
	require.NoError(t, reader.Close())

	// When
	status := run(output)

	// Then
	require.Equal(t, 1, status)
}
```

- With a `bytes.Buffer`, the test can check the greeting and the exit
  status without redirecting standard output.
- Closing the read end of the pipe makes the write fail. The command
  should return a status of `1`.

Run `make golang/integration-tests` to test the command, then
`make coverage` to include the library tests in the report.

With only the call to `os.Exit` in `main` left uncovered, the report
shows `Total test coverage: 80.0% (4/5)`.

### Test build tags {#what-does-the-build-tag-do}

The `integration` build tag excludes the command tests from
`make golang/unit-tests`. Use the following conventions for each
test suite.

- Keep unit tests outside `cmd/`.
- Start each test file under `cmd/` with `//go:build integration`
  followed by a blank line.
- For functional tests that exercise the compiled application, use the
  `e2e` tag and the `e2e/` directory.

| Target | What runs with the race detector |
| --- | --- |
| `golang/unit-tests` | `./...` with the project’s build tags |
| `golang/integration-tests` | `./cmd/...` with `integration` if `cmd/` exists |
| `golang/test` | Unit and integration tests |
| `golang/functional-tests` | `./e2e/...` with `e2e` if `e2e/` exists |
| `golang/coverage` | `./...` with `integration` and all packages measured |

To prevent Go from reusing a cached result after a service or
database changes, the integration, functional and coverage targets
pass `-count=1` to `go test`.

- Reserve `integration` and `e2e` for `*_test.go` files so the coverage
  check measures the same implementation that ships in the release
  build.
- Look in `cover.out` for the combined results that `go-test-coverage`
  checks against the threshold.

To enable additional build tags, pass a comma-separated list to
`GO_BUILD_TAGS`. The following command selects the SQLite
[database driver](configuration.md) and enables full-text search.

```sh
make GO_BUILD_TAGS=sqlite,fts5 test
```

`GO_BUILD_TAGS` applies to builds, tests, coverage, lint and the
vulnerability check.

## Modules and checks

The `golang/lint` target runs `go mod tidy -diff` to check `go.mod`
and `go.sum` without modifying them. After removing the last import
of a dependency, run the following commands to update the module
files and review the changes.

```sh
make golang/tidy
git diff -- go.mod go.sum
```

Run `make golang/fmt` to apply gofmt and GCI's import grouping,
including to files behind inactive build tags. In `greeting_test.go`,
GCI separates standard library imports, third-party packages and
packages from the current module with blank lines.

Once the module and formatting checks pass, `make golang/lint` runs
golangci-lint with the `integration` and `e2e` tags. See
`.golangci.yaml` for the Testify rule and the `bodyclose` check from
the [introduction](_index.md#your-first-makefile).

### Managing dependencies {#looking-after-your-dependencies}

| Target | What happens to the modules |
| --- | --- |
| `golang/depend` | Download the versions listed in `go.mod` |
| `golang/tidy` | Apply the changes shown by `go mod tidy -diff` |
| `golang/vendor` | Copy the dependencies into `vendor/` |
| `golang/upgrade` | Run `go get -u -t ./...` followed by `go mod tidy` |
| `golang/audit` | Use govulncheck to find vulnerabilities reachable from the application |

If `vendor/modules.txt` exists and `vendor/` isn't a symlink, the
upgrade also runs `go mod vendor`. Both `make golang/clean` and
`make golang/clean-all` leave those dependencies in place when removing
`bin/` and `cover.out`.

For a project that also uses npm, [exclude the Go files it
installs](polyglot.md#go-and-npm) from package discovery.
