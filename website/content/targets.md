---
title: Shared targets
weight: 20
group: Using .adbr
---

The name following `make` is the *target*. In a project containing
both [Go](golang.md) and [Python](_index.md#working-on-the-project),
prefix the `test` target with a language name to select a single
test suite.

- `make test` runs both suites.
- `make golang/test` runs only the Go suite.
- `make python/test` runs only the Python suite.

Run `make help` from the directory containing the Makefile to list
targets with descriptions. To include a [project's own
target](migration.md#keeping-project-targets) in the list, add a
description after `##` on the target line.

## The daily build

```sh
make
```

With no arguments, Make runs the `all` target defined in the shared
Makefile.

```makefile
all: depend .WAIT lint test
```

To complete `all`, Make must first run its three *prerequisites*,
`depend`, `lint` and `test`.
The `.WAIT` between `depend` and `lint` ensures that dependency
installation finishes before linting or testing starts, even when
Make runs several jobs at once.

Use `make -j4 all` to run up to four jobs in parallel. If two
suites reset the same database before each run, use `make all`
to run them in sequence.

## What runs

Run `make depend` once on a fresh checkout. Each target then runs
independently, so repeating `make unit-tests` skips the installation
step.

| Target | What it does |
| --- | --- |
| `depend` | Install dependencies for every language except Bash |
| `fmt` | Rewrite source for Bash, Expo, Go, [Hugo templates and stylesheets](hugo.md#formatting-templates), Node, Packer, Python and Terraform |
| `lint` | Check repository files and every selected language |
| `typecheck` | Check Expo, Node with TypeScript, and Python |
| `unit-tests` | Run the unit suite for Bash, Expo, Go, Node and Python |
| `integration-tests` | Run those languages' optional integration suites |
| `test` | Run unit and integration tests |
| `functional-tests` | Run the same languages' optional end-to-end tests |
| `coverage` | Check Expo, Go, Node and Python separately |
| `validate` | Validate Packer and Terraform configurations |
| `audit` | Check Expo, Go, Node, Python and Terraform |
| `build` | Build Expo, Go, Hugo, Node and packaged Python projects |
| `upgrade` | Update project dependencies for every language except Bash |
| `clean` | Remove [build and coverage outputs](cleanup.md) |
| `clean-all` | Also remove local dependencies, caches and saved plans |

A shared target succeeds without running any commands when none
of the project's languages implement it. The [CI workflow](ci.md)
uses this behaviour to run the same targets in every project.

- In a Go project, `make typecheck` has no work to do because the
  compiler checks types during the build.
- In a project that also includes Python, `make typecheck` runs ty.
- `make golang/typecheck` reports a missing rule because Go has no
  separate type checking target.

Creating a machine image or changing infrastructure requires an
explicit `make packer/build-image` or `make terraform/apply`. Neither
operation runs as part of `make build`.

## Repository checks

Use `make lint` to run the repository checks and the linters for
every included language, or specify a language to limit the checks
to its source files.

```sh
make lint
make golang/lint
```

To run an individual repository check, use the corresponding target
from the table below.

| Target | What it checks |
| --- | --- |
| `lint-actions` | Workflows with actionlint, workflows and composite actions with zizmor |
| `lint-make` | Root Makefile with checkmake |
| `lint-markdown` | Markdown and MDX with rumdl |
| `lint-secrets` | Files on disk with TruffleHog |
| `lint-spelling` | Spelling with typos |
| `lint-yaml` | YAML with yaml-lint |

### Workflow and secret scans

- `make lint-actions` uses actionlint to check workflow syntax and
  zizmor to scan workflows and composite actions under `.github/`.
  The offline scan fails the build for findings with at least
  medium severity and medium confidence.
- `make lint-secrets` uses TruffleHog to scan files on disk without
  trying any credentials it finds. A scan error fails the build.

### Dependency exclusions {#checking-somebody-elses-spelling}

The spelling, Markdown, secret and YAML checks, Ruff and ty skip
`.adbr/` and the dependency directories for the selected languages.
These include `node_modules/`, `vendor/`, `.venv/`, `.hugo_cache/` and
the `.terraform/` directory under `TF_ROOT`.

After the language includes, list lint patterns and secret scan paths
separately. Use `/**` for directory contents and `**/` to match at any
depth. Use a file path for a single file.

```makefile
ADBR_LINT_EXCLUDES += third_party/** **/dist/** generated/schema.yaml
ADBR_SECRET_EXCLUDES += third_party
```

Secret scanning ignores only its own list. Each entry is a literal
project-relative path, optionally prefixed with `**/` for any depth.
In this example it still checks the generated schema and build outputs.

The Node include skips
`node_modules/` and `.pnpm-store/` at any depth, including for secret
scans. It also skips `dist/` and `coverage/` at any depth and the root
`pnpm-lock.yaml` for formatting, spelling and YAML checks. Secret scans
still check those outputs and the lockfile.

> Adding a path to `.gitignore` alone does not exclude it from
> every linter.

## Tests and coverage

Check the number of tests each runner finds when adding a suite,
as some runners report success even for an empty directory.

- Run `make test` for unit and integration tests.
- For functional tests, start the services they depend on and run
  `make functional-tests` separately.

Coverage thresholds apply to each language independently.

- Go and Python each require 80% coverage across unit and integration
  tests. With 100% coverage in Go and 70% in Python, the build fails
  on Python.
- For [Node](node.md) and [Expo](expo.md), set the threshold in the
  `test:coverage` script.
- Bash has no coverage check.

## Managing .adbr

Each [setup](installation.md#setting-up-the-project) step has its
own target. To recreate a link without overwriting the workflow,
run `make adbr/setup/links`.

| Target | What it changes |
| --- | --- |
| `adbr/setup/links` | Updates the links for the selected languages |
| `adbr/setup/workflow` | Replaces `.github/workflows/build.yml` |
| `adbr/setup/renovate` | Replaces `renovate.json` |
| `adbr/setup` | Does all three and creates `.gitignore` if needed |
| `adbr/update` | [Updates the submodule](upgrades.md#updating-adbr) and repeats setup |

To list the languages Make found, run `make print-ADBR_LANGUAGES`.
The same prefix works with [other variables](configuration.md).
