---
title: Cleanup
weight: 23
group: Using .adbr
---

The `clean` target removes build output and coverage files for
every language in the Makefile. Use `make clean-all` to remove
the additional dependencies and caches listed under
[Dependencies and caches](#dependencies-and-caches).

> Some targets remove files during the build itself. Move scripts
> out of `bin/` before running `make golang/build`, which empties
> the directory on each build to remove obsolete executables.

Before building or cleaning, check the paths listed below.

- Move scripts, other source files, `.env` files, credentials,
  lockfiles and Terraform state somewhere safe.
- Check where any symlinks point. Writing through a link can
  overwrite files outside the output directory.

## Build and coverage files

In the [Go and Python project](polyglot.md#go-and-python), the command
goes into `bin/` and the Python distributions into `dist/`. To rebuild
the package without disturbing the executable, run these commands from
the repository root.

```sh
make python/clean
make python/build
```

The `python/clean` target removes `dist/` and the Python coverage
files. The next build creates a new wheel and source distribution
using the existing virtual environment (`.venv/`). Both the Go
executable (`bin/welcome`) and coverage report (`cover.out`)
remain in place.

| Target | Paths removed |
| --- | --- |
| `golang/clean` | `bin/` and `cover.out` |
| `hugo/clean` | `public/` under `HUGO_ROOT` |
| `node/clean` | `dist/` and `coverage/` |
| `python/clean` | `dist/`, `.coverage` and `htmlcov/` |
| `expo/clean` | `build/`, `coverage/`, `ios/build/`, `android/build/` and `android/app/build/` |

For Python and Expo, cleanup can remove more than the build produces.

- `make python/clean` removes `dist/` even if `pyproject.toml` has no
  `[build-system]` and `make python/build` does nothing. To keep a
  [Node build](polyglot.md#two-builds-one-directory) in `dist/`
  while removing the coverage report and data file, run
  `make python/clean-coverage`.
- `make expo/clean` removes all of `build/`, although each Expo build
  replaces just one subdirectory. Native sources in `ios/` and
  `android/` remain in place, including those Expo generated.

Bash, Packer and Terraform add no steps to `make clean`.

## Dependencies and caches

To recreate the Python virtual environment from `uv.lock` without
changing dependencies for other languages, run the following
commands. Record any packages installed by hand before removing
`.venv/`, as the lockfile may omit them.

```sh
make python/clean-venv
make python/depend
```

For each language in the project, `make clean-all` runs the
applicable targets below after `make clean`.

> Before running `make clean-all`, move any saved OpenTofu plans worth
> keeping outside the directories listed below.

| Target | Additional paths removed |
| --- | --- |
| `node/clean-modules` or `expo/clean-modules` | `node_modules/` |
| `expo/clean-cache` | `.expo/` and `android/.gradle/` |
| `hugo/clean-cache` | Root `.hugo_cache/`, site `resources/_gen/` and `.hugo_build.lock` |
| `python/clean-venv` | `.venv/` |
| `python/clean-cache` | `.pytest_cache/`, `.ruff_cache/` and `__pycache__/` at the root, plus bytecode caches under `src/` and `tests/` |
| `terraform/clean-cache` | `.terraform/` under `TF_ROOT` |
| `terraform/clean-plans` | `tfplan`, `tfplan.json`, `*.tfplan` and `*.tfplan.json` directly under `TF_ROOT` |

A language prefix limits the reset to one language.

- `make python/clean-all` removes Python distributions, coverage files,
  caches and the virtual environment.
- `make golang/clean-all` removes the same files as `make golang/clean`
  and leaves `vendor/` intact.

## Starting again

Cleanup leaves the configuration links and GitHub Actions workflow in
place. If the list of languages has changed, [repeat
setup](installation.md#setting-up-the-project) before reinstalling
dependencies with `make depend`.

Neither `make clean` nor `make clean-all` undoes source edits or
recovers files deleted from output directories.
