---
title: Configuration
weight: 21
group: Using .adbr
---

Make accepts variable assignments on the command line, in the
project Makefile and in the environment. For a single command,
place the assignment after `make`.

In a Go application that selects a database driver at compile time,
the build constraint in each source file determines which driver
to include.

- `//go:build sqlite` includes the SQLite driver when the `sqlite` tag
  is set.
- `//go:build postgres` does the same for PostgreSQL.

Use the tag from the source file to select the driver for a single test
run.

```sh
make GO_BUILD_TAGS=sqlite test
```

To display the current value of a variable, append its name to
`make print-`.

```console
$ make print-GO_BUILD_TAGS
GO_BUILD_TAGS =
```

The empty value indicates that subsequent commands use no extra
application tags. Go integration tests always include the
[`integration` tag](golang.md#what-does-the-build-tag-do).

## Project settings

To use SQLite for the usual development build, set `GO_BUILD_TAGS`
after the include in the project Makefile.

```makefile
include .adbr/languages/golang/golang.mk

GO_BUILD_TAGS := sqlite
```

With `:=`, the Makefile overrides a value from the environment
but accepts a value passed directly to Make.

```console
$ GO_BUILD_TAGS=postgres make print-GO_BUILD_TAGS
GO_BUILD_TAGS = sqlite
$ make GO_BUILD_TAGS=postgres print-GO_BUILD_TAGS
GO_BUILD_TAGS = postgres
```

- Before `make`, the shell passes `GO_BUILD_TAGS=postgres` in the
  environment and the Makefile's `:=` assignment replaces `postgres`
  with `sqlite`.
- After `make`, the assignment goes directly to Make and takes
  precedence over the Makefile. Use `make GO_BUILD_TAGS=postgres test`
  to run the tests with PostgreSQL.

To accept a driver from the environment as well, use `?=` and put the
assignment above the include.

```makefile
GO_BUILD_TAGS ?= sqlite

include .adbr/languages/golang/golang.mk
```

Make uses SQLite by default and accepts PostgreSQL from either
the environment or the command line.

```console
$ GO_BUILD_TAGS=postgres make print-GO_BUILD_TAGS
GO_BUILD_TAGS = postgres
$ make GO_BUILD_TAGS=postgres print-GO_BUILD_TAGS
GO_BUILD_TAGS = postgres
$ make print-GO_BUILD_TAGS
GO_BUILD_TAGS = sqlite
```

Make assigns `sqlite` only if `GO_BUILD_TAGS` is undefined. Below the
include, the same line has no effect because `golang.mk` has already
set an empty default.

### Defaults

| Variable | Purpose and default |
| --- | --- |
| `VERBOSE` | Show recipe commands. Defaults to `false`. |
| `ADBR_BUILD_BRANCH` | Branch that triggers push builds. Defaults to `main`. |
| `ADBR_BUILD_RUNNER` | CI runner. Defaults to `ubuntu-latest`, or `macos-latest` with Expo. |
| `GO_BUILD_TAGS` | Extra comma-separated Go build tags. Empty by default. |
| `HUGO_ROOT` | Hugo site directory. Defaults to `.`. |
| `HUGO_ENVIRONMENT` | Environment for module resolution, lint and build. Defaults to `production`. |
| `HUGO_PORT` | Port for `hugo/run`. Defaults to `1313`. |
| `HUGO_CHECK_UNUSED_TEMPLATES` | Fail lint on unused templates. Defaults to `true`. Set to `false` for [partial theme demos](hugo.md#testing-a-theme). |
| `PACKER_ROOT` | Packer template directory. Defaults to `.`. |
| `TF_ROOT` | OpenTofu working directory. Defaults to `.`. |
| `TF_AUTO_APPROVE` | Skip confirmation for `terraform/apply`. Defaults to `false`. |

### Working directories

Set the working directory after the include using `:=` and an
existing path relative to the project root. OpenTofu has
[additional path restrictions](terraform.md#choosing-a-directory).

In the following Makefile, Hugo runs in `website/` and keeps its
cache in `.hugo_cache/` at the project root.

```makefile
include .adbr/languages/hugo/hugo.mk

HUGO_ROOT := website
```

### When settings take effect

- Put `VERBOSE := true` before the includes to show every command,
  since Make checks `VERBOSE` when it reads the shared Makefile.
  For a single run, use `make VERBOSE=true lint`.
- After changing [`ADBR_BUILD_BRANCH`](ci.md#choosing-the-push-branch)
  or [`ADBR_BUILD_RUNNER`](ci.md#choosing-a-runner) in the Makefile,
  regenerate the workflow with `make adbr/setup/workflow`.

## Choosing tools

By default, `make python/lint` runs Ruff from the project's virtual
environment. To try a newer version without changing `uv.lock`,
install it separately and substitute the path to that executable
for `/opt/ruff/bin/ruff`.

```sh
make RUFF=/opt/ruff/bin/ruff python/lint
```

The `RUFF` variable applies to both linting and formatting.
Omit the assignment to use the project's virtual environment again.

For additional tools, keep a separate `mise.toml` in the project
root.

- `mise ls` lists the installed versions.
- `mise config ls` lists the configuration files.

### Executable names

Unless a different value appears in brackets, each executable
defaults to the variable name in lower case.

| Scope | Variables |
| --- | --- |
| Make and setup | `AWK`, `SORT`, `GIT`, `STOW`, `ENVSUBST` |
| Shared lint | `ACTIONLINT`, `ZIZMOR`, `CHECKMAKE`, `RUMDL`, `TRUFFLEHOG`, `TYPOS`, `YAML_LINT` (`yaml-lint`) |
| Bash | `BATS`, `SHFMT`, `SHELLCHECK`, `XARGS` |
| Go | `GO`, `GOLANGCI_LINT` (`golangci-lint`), `GO_TEST_COVERAGE` (`go-test-coverage`), `GOVULNCHECK` |
| Node | `NODE`, `NPM` (npm or pnpm), `TSC` (`./node_modules/.bin/tsc`) |
| Expo | `NPM`, `TSC` (`./node_modules/.bin/tsc`), `EXPO` (`./node_modules/.bin/expo`), `EXPO_DOCTOR` (`expo-doctor`), `MAESTRO`, `GRADLE` (`./android/gradlew`) |
| Python | `PYTHON` (`python3`), `UV`, `RUFF`, `TY`, `PYTEST`, `FIND` |
| Hugo and Packer | `HUGO`, `BIOME`, `GOTMPLFMT`, `PACKER` |
| Terraform | `TOFU`, `TFLINT`, `TRIVY`, `TF_SUMMARIZE` (`tf-summarize`) |

## Adding a check

To run a [project target](migration.md#keeping-project-targets) on
every build, add it as a prerequisite of `lint`.

For a project that must ship a licence, define a target called
`check-license` in the project Makefile. Append the following lines,
with a tab before `test`.

```makefile
.PHONY: lint check-license
lint: check-license

check-license: ## Check the distribution licence
	test -s LICENSE
```

- Run `make check-license` on its own to check for a non-empty
  `LICENSE` file in the project root.
- Run `make lint` to include the usual checks as well. Make combines
  the prerequisites from both definitions of `lint`.

Keep the command under `check-license`. The `.PHONY` declaration covers
both targets so the project's Makefile passes `make lint-make`.
