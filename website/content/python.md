---
title: Python
weight: 16
group: Language guides
---

The Python Makefile uses uv to manage the project's virtual
environment. It runs Ruff, ty and pytest in that environment,
so the same checks work for a single module or an installable package.

[Add .adbr](installation.md#adding-adbr) and save the following
include in the root `Makefile`.

```makefile
include .adbr/languages/python/python.mk
```

## Creating the environment

[Run setup and install Python and
uv](installation.md#setting-up-the-project). To specify which
development dependencies uv installs in the virtual environment, create
`pyproject.toml` alongside the Makefile or add the missing dependencies
to the existing file.

```toml
[project]
name = "hello"
version = "0.1.0"
requires-python = ">=3.12"

[dependency-groups]
dev = ["ruff", "ty", "pytest", "pytest-cov"]

[tool.pytest.ini_options]
pythonpath = ["."]
```

Create the environment and resolve the dependencies.

```sh
make python/depend
```

On the first run, uv creates `.venv/` and records the resolved
versions in `uv.lock`. Commit the lockfile with `pyproject.toml`
so that a fresh checkout uses the same versions of pytest and
the other development tools.

When `uv.lock` exists, `make depend` passes `--locked` to uv.
If a change to `pyproject.toml` requires a new resolution, run
`uv lock` before repeating `make depend`.

## Writing a test

Create `src/hello.py` with a function that returns a greeting.

```python
def greeting(name: str) -> str:
    return f"Hello {name}"
```

Create `tests/unit/test_hello.py` with a test for the return value.

```python
from src.hello import greeting


def test_greeting():
    assert greeting("Sam") == "Hello Sam"
```

The test can import `src.hello` even though there's no installed
package called `hello` because the pytest configuration adds the
project root to `pythonpath`.

Run the build, type check and coverage check from the project root.

```sh
make all
make typecheck
make coverage
```

The test covers both statements in `src/hello.py`. Since Make
runs Ruff, ty and pytest through uv, the commands work without
activating `.venv/` in the shell.

### Fixing lint errors

An unused `import os` in `src/hello.py` produces the following
message from `make lint`.

```text
F401 [*] `os` imported but unused
```

The asterisk indicates that Ruff can remove the unused import
automatically when running `make fmt`.

### Coverage of unimported modules {#covering-code-we-havent-imported}

Coverage includes all modules under `src/`, even those the tests
never import. The following `src/goodbye.py` adds one untested
statement to the package.

```python
message = "Goodbye"
```

The report from `make coverage` includes both files.

```text
src/goodbye.py       1      1   0.00000000%
```

The two statements in `src/hello.py` account for 66.67% of the three
statements in `src/`. Add a test for the new module or remove the
example file before repeating the check.

## Running the checks

| Target | Behaviour |
| --- | --- |
| `python/fmt` | Apply Ruff fixes and formatting |
| `python/lint` | Check both without changing files |
| `python/typecheck` | Check types with ty |
| `python/unit-tests` | Run pytest on `tests/unit/` |
| `python/integration-tests` | Run `tests/integration/` if present |
| `python/test` | Run unit and integration suites |
| `python/functional-tests` | Run `tests/functional/` if present |
| `python/coverage` | Require 80% across unit and integration tests |
| `python/audit` | Run `uv audit --locked` |
| `python/upgrade` | Update `uv.lock` with `uv lock --upgrade` |

Leave the integration and functional test directories empty or omit
them until needed. An integration test for `hello.py` can use the same
filename as the unit test (`test_hello.py`) because pytest loads them
under different module names with `--import-mode=importlib`.

Coverage includes all modules under `src/` (including namespace
packages), which is why `goodbye.py` appears in the report even
though neither suite imports it. The minimum comes from .adbr's
`coverage.ini` and overrides any value in `[tool.coverage]` in
`pyproject.toml`.

## Building a distribution

The `python/build` target creates a distribution only when
`pyproject.toml` contains a `[build-system]` section.

With `name = "hello"` in `pyproject.toml`, the `uv_build` backend looks
for a package under `src/hello/` by default. To turn the single file
into that package, make these changes.

1. Create `src/hello/` and move `src/hello.py` to `src/hello/__init__.py`.
2. Change the import in the test to `from hello import greeting`.
3. Append the build system configuration to `pyproject.toml`.

```toml
[build-system]
requires = ["uv_build>=0.14,<0.15"]
build-backend = "uv_build"
```

> The next build clears `dist/`. Move any existing [Node build](polyglot.md#two-builds-one-directory)
> or other files out of the directory first.

```sh
uv lock
make depend
make test
make build
```

List the contents of `dist/` to check the distribution files.

```console
$ ls -1 dist
hello-0.1.0-py3-none-any.whl
hello-0.1.0.tar.gz
```

The `.whl` file is the wheel and the `.tar.gz` file is the source
distribution. Removing `[build-system]` skips future builds but leaves
earlier distributions in `dist/`. To [remove them](cleanup.md), run
`make python/clean`.
