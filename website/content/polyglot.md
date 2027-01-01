---
title: Polyglot projects
weight: 22
group: Using .adbr
---

To build a project written in several languages, include each
language's build rules in the project Makefile. A shared target
such as `make test` runs the tests for every language in the
project, while `make python/test` runs only the Python suite.

## Go and Python

1. Start with the [Go command](golang.md#adding-a-command) and its
   [integration tests](golang.md#tests-and-coverage).
2. Copy `pyproject.toml`, `uv.lock`, `src/` and `tests/` from the
   [Python package](python.md#building-a-distribution) into the Go repository.
   The two manifests, `go.mod` and `pyproject.toml`, belong in
   the same directory.
3. Add the Python include to the existing Makefile.

```makefile
include .adbr/languages/golang/golang.mk
include .adbr/languages/python/python.mk
```

After [repeating setup](installation.md#setting-up-the-project) and
installing the Python tools with `mise install`, check which languages
Make found.

```console
$ make print-ADBR_LANGUAGES
ADBR_LANGUAGES = golang python
```

Run the following commands from the repository root.

```sh
make
make typecheck
make coverage
```

- `make` installs dependencies and runs the linters and tests for
  both languages. The Python build uses uv, Ruff and pytest.
- `make typecheck` runs ty on the Python code. Go already checks types
  during compilation.
- `make coverage` requires 80% coverage in each language. Even with
  100% coverage in Go, the build fails if Python falls below 80%.

### Testing across languages {#checking-the-two-greetings}

A functional test can compare the output of a compiled Go command
with the return value of a Python function. Create
`tests/functional/test_greeting.py` with the following test.

```python
import subprocess

from hello import greeting


def test_greetings_match():
    output = subprocess.check_output(["./bin/welcome"], text=True)
    assert output == greeting("Sam") + "\n"
```

> Move any files worth keeping out of `bin/` and `dist/` before
> building. The Go and Python builds clear those directories.

```sh
make build
make functional-tests
```

The build writes the Go executable to `bin/welcome` and the Python
distributions to `dist/`. Each language then runs its own functional
test target.

- Without an `e2e/` directory, Go reports `No functional tests found`.
- Pytest runs `test_greeting.py` against the compiled command.

If the Python function returns `Hi Sam` while the command prints
`Hello Sam`, pytest reports the following difference.

```text
E       AssertionError: assert 'Hello Sam\n' == 'Hi Sam\n'
```

To repeat the comparison, run `make python/functional-tests`.
Rebuild `bin/welcome` with `make golang/build` first if the Go
source has changed.

> The `test` target excludes functional tests. In [CI](ci.md#publishing-the-result),
> run `make functional-tests` after `make build` in the same job
> so the executable is available to pytest.

## One build, several roots

To build a [documentation site](hugo.md) and validate the
[OpenTofu configuration](terraform.md) and [Packer template](packer.md)
alongside the application, append the following to the same Makefile.

```makefile
include .adbr/languages/hugo/hugo.mk
include .adbr/languages/terraform/terraform.mk
include .adbr/languages/packer/packer.mk

HUGO_ROOT := website
TF_ROOT := infrastructure
PACKER_ROOT := images
```

Leave the Go and Python files in place and add the files from the other
guides under their own directories.

- `website/hugo.toml` configures the site. Sites using Hugo Modules
  also have a separate `website/go.mod`.
- `infrastructure/main.tf` contains the OpenTofu configuration.
- `images/main.pkr.hcl` contains the Packer template.

After repeating setup and running `mise install` for the additional
tools, run the following commands.

```sh
make depend
make lint
make validate
make build
```

- `make validate` checks the Packer template and the OpenTofu
  configuration. [Building an image](packer.md#building-an-image)
  and [applying a plan](terraform.md#applying-changes) each require
  a separate command.
- `make build` writes the site to `website/public/`, the Go command
  to `bin/` and the Python distributions to `dist/`.

### A second environment

Each root variable (`HUGO_ROOT`, `TF_ROOT` or `PACKER_ROOT`) selects
one directory at a time. To validate a second copy of the [OpenTofu
configuration](terraform.md#your-first-plan), create
`infrastructure/staging/` and copy only the sample `main.tf` into it.

Specify the same `TF_ROOT` for initialisation and validation.

```sh
make TF_ROOT=infrastructure/staging terraform/depend
make TF_ROOT=infrastructure/staging terraform/validate
```

Omitting the second override initialises staging but validates the
configuration selected in the Makefile.

## Go and npm

When `node_modules/` lies inside a Go module, `go list ./...` may
include Go packages installed by npm. To exclude those packages
from tests and coverage, add the following line to `go.mod`.

```sh
go mod edit -ignore=./node_modules
```

Commit `go.mod` so that every checkout tests the same packages.

For a Go project with an [Expo app](expo.md), omit the Node include
because the Expo Makefile already installs npm packages and runs
the scripts in `package.json`.

## Sharing test directories

Bats looks for `.bats` files and pytest recognises `test_hello.py`,
so the two runners can share a directory without running each
other's tests.

Move just the two test files (`hello.bats` and `test_hello.py`) from
the [Bash](bash.md) and [Python](python.md) examples into
`tests/unit/`. Leave the source files where they are and include both
languages.

```makefile
include .adbr/languages/bash/bash.mk
include .adbr/languages/python/python.mk
```

After setup and dependency installation, compare the results of
these three commands.

```sh
make bash/test
make python/test
make test
```

The last command runs both suites once each. The same arrangement
works for `tests/integration/` and `tests/functional/`, although
functional tests require a separate `make functional-tests`.

## Two builds, one directory

Both the [Node package](node.md#dependencies-and-outputs) and
the [Python package](python.md#building-a-distribution) write
to `dist/`. Since each build empties the directory before writing
its own files, the second build removes the first build's output.

If the project's npm `build` script uses `dist/`, move each result
to a separate directory under `artifacts/` before starting the next
build.

> Run these builds in sequence. A parallel build can delete files while
> the other build is still writing them.

```sh
mkdir artifacts
make node/build
mv dist artifacts/web
make python/build
mv dist artifacts/python
```

To publish both from CI, put these commands in a separate workflow
and publish the two directories from there. [Cleaning](cleanup.md)
either project also removes `dist/`.
