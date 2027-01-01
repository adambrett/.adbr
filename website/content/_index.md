---
title: Introduction
weight: 1
group: Getting started
---

.adbr is an opinionated build framework for GNU Make. A single
`include` gives a project the build rules and recommended checks
for any [supported language](#where-to-begin).

Each language defines the same [targets](targets.md) for common
tasks. With both Go and Python in the Makefile, `make lint` runs
golangci-lint on the Go packages and Ruff on the Python source.

To use newer versions of the tools and the recommended settings
for each language, [update .adbr](upgrades.md#updating-adbr)
without changing the project Makefile.

After [setting up a checkout](installation.md#joining-a-project),
run the build from the project root before making any changes.

```sh
make
```

By default, `make` installs dependencies, lints the code and runs
the unit and integration tests.

## Your first Makefile

For an existing Go module, [add the submodule](installation.md#adding-adbr)
and save this line in `Makefile` at the root of the repository.
For a new module, follow the [Go guide](golang.md) to create the
package and its first test.

```makefile
include .adbr/languages/golang/golang.mk
```

The Go include defines the [shared targets](targets.md), including
`lint` and `test`. To link the Go tool definitions and linter
configuration and generate the GitHub Actions workflow,
[run setup](installation.md#setting-up-the-project).

In addition to the standard golangci-lint checks, `make lint` uses
the `bodyclose` check in `.golangci.yaml` to report HTTP response
bodies left open by the application.

```text
status.go:7:27: response body must be closed (bodyclose)
```

The Go Makefile also enables the race detector for unit tests
and for integration tests under `cmd/`. In [continuous integration](ci.md),
`make coverage` fails the build if those tests cover less than
80% of the code.

## Using several languages {#working-on-the-project}

For a repository containing a Go service and its Python client,
add the Python include to the same Makefile.

```makefile
include .adbr/languages/golang/golang.mk
include .adbr/languages/python/python.mk
```

[Repeat setup](installation.md#setting-up-the-project), add the
[Python development dependencies](python.md#creating-the-environment)
to `pyproject.toml` and run the build from the repository root.

```sh
make
```

The build installs the Python dependencies with uv and runs pytest
alongside the Go tests. To repeat the tests after editing a file,
choose the target according to the scope of the change.

- `make test` runs the service and client suites.
- `make python/test` runs only the client suite.
- `make functional-tests` runs the functional tests. Build and start
  any services the tests require before running this target.

The [polyglot guide](polyglot.md#checking-the-two-greetings) shows
how to call a Go executable from a Python test.

## Where to begin

- For an existing .adbr project, [install the tools and run the first build](installation.md#joining-a-project).
- For a new project, [install the prerequisites](installation.md)
  and follow the guide for [Bash](bash.md), [Go](golang.md),
  [Hugo](hugo.md), [Node](node.md), [Packer](packer.md),
  [Python](python.md) or [Terraform](terraform.md) in an empty Git
  repository. For [Expo](expo.md), start with an Expo app.
- To replace an existing build, follow the [migration guide](migration.md).
- For projects with several languages, see [Polyglot projects](polyglot.md).
