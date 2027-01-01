---
title: Bash
weight: 10
group: Language guides
---

The Bash Makefile uses ShellCheck to lint scripts, shfmt to format
them and [Bats](https://bats-core.readthedocs.io/) to run tests.

## Your first script

[Add .adbr](installation.md#adding-adbr) and save the following
include in the root `Makefile`.

```makefile
include .adbr/languages/bash/bash.mk
```

[Run setup](installation.md#setting-up-the-project), then create
`hello.sh` in the same directory as the Makefile.

```bash
#!/usr/bin/env bash

set -euo pipefail

printf 'Hello %s\n' "$1"
```

Run the script with a name.

```console
$ bash hello.sh Sam
Hello Sam
```

If the caller omits the name, the `-u` option in `set -euo pipefail`
causes Bash to report an unbound variable when the script reads `$1`.

## Testing with Bats

Create `tests/unit/hello.bats` with a test for the greeting.

```bash
#!/usr/bin/env bats

@test "greets the caller" {
	run bash "$BATS_TEST_DIRNAME/../../hello.sh" Sam
	[[ $status == 0 && $output == 'Hello Sam' ]]
}
```

Use `$BATS_TEST_DIRNAME` to locate the script relative to the test
file, regardless of the directory from which Bats runs.

By default, a command that returns a non-zero exit status fails
the test immediately. The `run` helper captures the status and
output of the command so that the test can check both values.

| Variable | Expected value for `bash hello.sh Sam` |
| --- | --- |
| `$status` | `0` |
| `$output` | `Hello Sam` |

Run the unit tests from the repository root.

```console
$ make bash/unit-tests
1..1
ok 1 greets the caller
```

If the script prints `Goodbye Sam` with an exit status of zero,
the output assertion fails and Bats reports `not ok 1 greets the caller`.

### Testing an error

To check the exit status when the caller omits the name, append
a second test to `tests/unit/hello.bats`.

```bash
@test "requires a name" {
	run bash "$BATS_TEST_DIRNAME/../../hello.sh"
	[[ $status != 0 ]]
}
```

Without `-u`, Bash substitutes an empty string for the missing
argument and the second test fails.

- Run `make test` to check both cases.
- Run `make all` to include the lint and formatting checks.

## Commands

To check the scripts without running the tests, run `make bash/lint`.
The first call to shfmt finds the files for ShellCheck and the
second displays the proposed formatting changes.

Before applying the changes with `make bash/fmt`, review the files
linked during setup (`.shellcheckrc` for ShellCheck and
`.editorconfig` for shfmt).

| Target | Bats suite |
| --- | --- |
| `bash/unit-tests` | `tests/unit/`, required |
| `bash/integration-tests` | `tests/integration/`, optional |
| `bash/test` | Unit and integration |
| `bash/functional-tests` | `tests/functional/`, optional |

Bats searches each suite recursively for `.bats` files, so
subdirectories need no extra configuration and [Python tests](python.md)
can share the same directories. Omit optional directories until
the corresponding suites exist.

Bash adds no steps to `make depend`, `make coverage` or `make build`.
