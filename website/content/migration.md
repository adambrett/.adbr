---
title: Migrating a project
weight: 3
group: Getting started
---

An existing project can use .adbr alongside its current build.
Include the Makefile for each language or tool the project uses
and retain any targets specific to the project.

## Preparing the project {#make-room-for-setup}

Start on a branch with a clean working tree. Run the existing
build, record the number of tests in each suite and save a copy
of the release files outside the project for comparison.

Before running [setup](installation.md#setting-up-the-project),
check the following files and directories.

- Move any deployment jobs out of `.github/workflows/build.yml`
  and save custom Renovate rules. Setup replaces both the workflow
  and `renovate.json`.
- If the project has an `.editorconfig` file, compare it with
  `.adbr/languages/shared/dot-editorconfig` after adding the submodule.
  Move the local file aside before setup so that Stow can create
  the link. Editing the link changes the file in the submodule.
- Move source files out of [directories the build clears](cleanup.md).
  A Go build empties `bin/` even if it contains untracked shell
  scripts that Git cannot restore. If the old build installs tools
  there, change its install directory before comparing builds.

## Running the existing build {#keep-the-old-build-available}

If the project already has a Makefile, rename it to `Makefile.previous`.
Use Make's `-f` option to run a target from the original file.
For a project with a `test` target, run the following commands.

```sh
git mv Makefile Makefile.previous
make -f Makefile.previous test
```

Update any references to the old filename in `Makefile.previous`
and check that the test results match the original run.

For projects without a Makefile, continue to use the existing build
commands for comparison.

## Creating the Makefile {#create-the-new-makefile}

[Add the submodule](installation.md#adding-adbr) and create a
`Makefile` in the repository root.

1. Copy the `include` from the guide for the project's language or
   tool. For a [polyglot project](polyglot.md), put the includes in the
   same file.
2. Check the project's file layout and configuration against each
   guide.

| Guide | What to check |
| --- | --- |
| [Bash](bash.md) | Where Bats looks for tests |
| [Go](golang.md) | Command directories and test build tags |
| [Python](python.md) | Development dependencies and pytest directories |
| [Node](node.md) | [Existing npm scripts](node.md#using-existing-scripts) |
| [Expo](expo.md) | Jest configuration and native build tools |
| [Hugo](hugo.md) | Which directory contains the site |
| [Packer](packer.md) | Which directory contains the templates |
| [Terraform](terraform.md) | Which configuration OpenTofu validates |

### Keeping project targets

Put the project's own targets below the includes.

- Copy existing rules from `Makefile.previous` along with any variables
  they use. Leave the old definitions of [shared
  targets](targets.md#what-runs) such as `test` in the old file for
  comparison.
- To run a check on every build, [add it to an existing
  target](configuration.md#adding-a-check).
- If the project needs no custom targets, [compare the two
  builds](#match-the-old-behaviour).

### Node example

In this Node application, `npm run seed` loads sample data.
The following Makefile adds a `make seed` target for the same
command.

For other projects, substitute the appropriate include, target name
and command.

```makefile
include .adbr/languages/node/node.mk

.PHONY: seed
seed: ## Load sample data
	$(NPM) run seed
```

- Indent the command with a tab. The Node Makefile sets `NPM` to `npm`
  by default and to `pnpm` when the root contains `pnpm-lock.yaml`.
- `.PHONY` tells Make to run the command even if a file called `seed`
  exists.
- The comment after `##` describes the target in `make help`.

The default target remains `all`. The application loads sample
data only when running `make seed`.

## Comparing the builds {#match-the-old-behaviour}

[Run setup and install the tools](installation.md#setting-up-the-project),
then run `make depend`. Before switching CI, verify that the
[shared targets](targets.md#what-runs) run the same checks and
produce the same release files as the original build.

- For an application, run `make test` and compare the number of tests
  in each suite. If a suite is missing, use `make VERBOSE=true test`
  to check the directories, build tags or scripts the runner uses.
  For Go, use `GOFLAGS=-v make test` to see individual test names.
- For a Go library, compare the packages in the old coverage report
  with `cover.out`. [Go coverage](golang.md#tests-and-coverage)
  includes example programs in the module.
- If the old build included end-to-end tests, run
  `make functional-tests` separately.
- For a site, run `make build` and compare the published pages and
  assets with the previous output.
- For Packer or Terraform, run `make validate` and check which
  templates or configuration it reads.

Verify that a failure in each suite causes its Make target to
return a non-zero exit status. Compare the results of `make lint`
and, where applicable, `make coverage` with the original checks.

For projects that produce release files, run `make build` and
compare the output with the copies saved earlier.

## Switching CI {#switch-ci}

Check every workflow that runs Make. After renaming the Makefile,
use `make -f Makefile.previous` in jobs that still need the old build.
Jobs that use the new Makefile must [check out the submodule and
install the tools](installation.md#joining-a-project). Keep any steps
that install native dependencies. Run `make lint-actions` to check
both old and new workflows.

1. [Commit the setup](installation.md#committing-the-setup) and run the
   [CI commands](ci.md#reproducing-a-build) in a fresh clone. A tool
   left over from the old build can hide a missing dependency.
2. Check the names of the required checks in the branch protection
   settings before retiring the old jobs. Keep extra checks and
   approvals in separate workflows.
3. If the project had a Makefile, remove `Makefile.previous` once
   the new build passes the same checks.

To undo the migration, revert the migration commit,
initialise the submodules in the restored checkout and put back
any untracked files moved aside earlier.
