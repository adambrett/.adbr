---
title: Troubleshooting
weight: 32
group: Maintenance
---

Start with the target name in Make's final error message.

```text
make: *** [.adbr/languages/bash/bash.mk:38: bash/unit-tests] Error 1
```

The number after `bash.mk` points to the command that ran the tests.
The name after it (`bash/unit-tests` here) is the target that failed.
Repeat that target with `VERBOSE=true` to see the command as well as
its output.

```sh
make VERBOSE=true bash/unit-tests
```

Look a few lines above the final error for the failed test.

```text
not ok 1 greets the caller
# (in test file tests/unit/hello.bats, line 5)
#   `[[ $status == 0 && $output == 'Hello Sam' ]]` failed
```

In the [Bash example](bash.md#testing-with-bats), run `bash hello.sh Sam`
directly to compare the script's output (`Goodbye Sam`) with the
expected greeting (`Hello Sam`).

## Make can't find an include

If Make can't find `.adbr/languages/golang/golang.mk`, check the
submodule first.

```sh
git submodule status
```

Read the character immediately before the commit.

| Output | What it means |
| --- | --- |
| `-` | Git hasn't initialised the submodule |
| `+` | The checkout differs from the recorded commit |
| No entry for `.adbr` | Check the [submodule setup](installation.md#adding-adbr) |

Save any work inside the submodule before checking out the recorded
revision from the repository root.

```sh
git submodule update --init --recursive
```

### No rule to make target .WAIT

The `.WAIT` prerequisite requires GNU Make 4.4 or later. Check
the version with `make --version`.

On a Mac, run `command -v make` and `command -v bash` to check
whether the shell still finds [the macOS versions](installation.md#macos)
ahead of the Homebrew installations.

## Setup refuses a file

### Stow won't link .editorconfig

Run `ls -l .editorconfig` to identify the conflict.

- For an existing file, compare it with .adbr's version and move
  the local copy somewhere safe before repeating `make adbr/setup`.
- For a broken link, [check the submodule](#make-cant-find-an-include)
  first. Initialising `.adbr` may restore the missing file.
  Remove the link only if it's obsolete.

### Unsafe directory or unsafe file

Repeat the path checks without writing any files.

```sh
make adbr/setup/validate
```

Inspect the path in the `Unsafe directory` or `Unsafe file` message.

- Check each parent directory for symlinks. Setup refuses to follow
  them in the configuration and workflow directories it writes to.
- If `.gitignore`, `.github/workflows/build.yml` or `renovate.json`
  already exist, check that each is a regular file.

Stow checks for [existing configuration
files](#stow-wont-link-editorconfig) when it creates the links, so a
conflict can still surface after validation succeeds.

### mv: illegal option -- -

On macOS, run `mv --version`. If that also fails, put Homebrew's
`coreutils/libexec/gnubin` directory ahead of `/bin` on the
[search path](installation.md#macos) so setup finds GNU `mv`.

## A tool is missing

If `make python/test` can't find `uv` after `mise install`, run
these commands from the directory containing the Makefile.

```sh
mise config ls
mise ls
make print-UV
command -v uv
```

1. Look for `10-adbr-python.toml` in the output of `mise config ls`.
   If the Python include came after setup, save any workflow and
   Renovate edits and repeat `make adbr/setup`.
2. Check `mise ls` for the version of uv the project requests.
   Review any configuration mise asks to trust before running
   `mise install`.
3. Check the executable named by `make print-UV`. A result of
   `UV = uv` means Make looks for `uv` on `PATH`. If `command -v uv`
   prints nothing, check that mise is active in the current shell.

If uv runs but can't find pytest, check the [development
dependencies](python.md#creating-the-environment) in `pyproject.toml`
and run `make depend`. Since pytest lives in `.venv/`,
`make python/test` can work even when `command -v pytest` prints
nothing.

For [other tools](configuration.md#choosing-tools), substitute the
corresponding variable and executable. If the missing tool is a local
npm dependency such as `tsc`, check `package.json` and run `make depend`.

### The Go version used to build golangci-lint is too old

A copy of golangci-lint built with Go 1.26 can't lint a Go 1.27
project, even with Go 1.27 installed. Check which executable the
shell finds in the [mixed project](polyglot.md#one-build-several-roots).

```sh
go version
command -v golangci-lint
golangci-lint version
mise which golangci-lint
```

Compare the path with the one mise selects for the project. If they
differ, activate the project's mise tools ahead of the other copy on
`PATH`.

## Missing tests or checks {#a-check-passes-too-quickly}

Check which languages Make found and how many tests each runner
reports.

```sh
make print-ADBR_LANGUAGES
make unit-tests
make integration-tests
```

Without the Node include, `make test` can pass without running any
JavaScript tests. Running `make node/test` directly reports that
there's no such rule.

If the language appears in the list but tests are missing, compare
filenames, optional npm scripts and Go build tags with the language
guide. Run `make functional-tests` separately for functional tests.

For JavaScript projects, check the type and coverage settings as well.

- `make node/typecheck` needs a root `typecheck` script or
  `tsconfig.json`. The script takes precedence.
- For Node and Expo, configure `test:coverage` to exit with a non-zero
  status when coverage falls below the chosen threshold.

## CI fails after a local pass

### Coverage failures {#all-the-tests-passed}

If the last line of the pytest report says `1 passed`, look a few
lines above it for a coverage failure.

```text
FAIL Required test coverage of 80% not reached. Total coverage: 66.67%
```

Run `make coverage` and look for uncovered lines in the report.

- In the [Python example](python.md#covering-code-we-havent-imported),
  adding `src/goodbye.py` without a test drops coverage below 80% even
  though the existing test passes.
- In the [Go example](golang.md#tests-and-coverage), look for
  `cmd/welcome/main.go` under `Files with uncovered lines`.

### The dependencies won't install

Run `make depend` locally. If the manifest and lockfile disagree,
update the lockfile with the project's package manager and commit
both files together.

For failures confined to GitHub, check `git status --short` for
uncommitted files or links. Compare `git -C .adbr rev-parse HEAD`
with [the revision CI uses](ci.md#workflow-revision). A local
`make all` runs only three of the [eight CI steps](ci.md#reproducing-a-build).

## A build fails or output disappears

### Duplicate Go command

On a case-insensitive file system, `cmd/cli/mail` and `cmd/tools/Mail`
would both write to the same file in `bin/`. Rename the last directory
in one of the paths even if the local file system distinguishes between
them. The duplicate check ignores case on every platform.

### Hugo built the site but lint failed

If Hugo reports `Template /unused.html is unused`, check the
template name and the pages that should use it. Hugo can
generate the home page and still [fail the build](hugo.md#publishing)
on that warning. If a theme's demo deliberately leaves some templates
unused, [disable the unused template check](hugo.md#testing-a-theme).

### Checking the working directory

Check the configured paths without running the tools themselves.

| Show the setting | Check the directory |
| --- | --- |
| `make print-HUGO_ROOT` | `make hugo/check-root` |
| `make print-PACKER_ROOT` | `make packer/check-root` |
| `make print-TF_ROOT` | `make terraform/check-root` |

Use real directories inside the project for output. For OpenTofu,
check for a configuration file directly under `TF_ROOT`.

If a shared linter fails before reading any files, run
`make adbr/check-lint-excludes` to check the paths it needs to skip.

### Missing Node build {#my-node-builds-disappeared}

A Python package build empties `dist/`, including any previous
Node build. [Save the first result](polyglot.md#two-builds-one-directory)
before starting the second and check the [cleanup paths](cleanup.md)
before trying `make clean-all`.
