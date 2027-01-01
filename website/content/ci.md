---
title: Continuous integration
weight: 30
group: Maintenance
---

The GitHub Actions workflow runs the same Make targets available
locally. In addition to the checks included in `make all`, the
workflow checks types and test coverage, validates configuration,
audits dependencies and builds the project.

## When it runs

Commit the workflow that
[setup](installation.md#setting-up-the-project) creates in
`.github/workflows/build.yml` along with the submodule reference,
configuration links and lockfiles.

GitHub builds each push to `main` independently. Other branches don't
start a push workflow. Opening or updating a pull request starts a
build and cancels any previous build for that pull request. Manual
builds from the Actions tab don't interrupt other builds.

### Choosing the push branch

If the project uses another branch, set its name in the Makefile:

```makefile
ADBR_BUILD_BRANCH := release/stable
```

Use one Git branch name containing only letters, digits, dots,
underscores, hyphens and slashes. Setup rejects wildcard patterns.

> `make adbr/setup/workflow` replaces `.github/workflows/build.yml`.
> Save any edits to that file first.

Run `make adbr/setup/workflow` and commit the Makefile and workflow
together. Repeat this step if the branch changes. The filter only
applies to pushes, not to pull requests or manual builds.

### Workflow revision

The workflow checks out the submodule and runs the setup and build
actions in `.adbr/.github/actions/`. To see the revision recorded
for CI, run the following command from the project root.

```sh
git rev-parse HEAD:.adbr
```

After [checking out that revision](upgrades.md#catching-up-with-your-team),
read `.adbr/.github/actions/build/action.yml` to see the build steps.

## Reproducing a build

The GitHub Actions job checks out the project and its submodules,
sets up the GNU utilities, checks the version of Make and installs
the tools listed in the project's mise configuration.

After [setting up a local checkout](installation.md#joining-a-project),
run the same [targets](targets.md#what-runs) from the directory
containing the Makefile.

```sh
make depend
make lint
make typecheck
make test
make coverage
make validate
make audit
make build
```

To reproduce a failure, install the dependencies and run the failed
target separately. The default `make all` target covers only `depend`,
`lint` and `test`.

In the [Go example](golang.md#tests-and-coverage), the library test
passes but covers only one of the five statements in the package
and command. Running `make coverage` locally reports the same failure
as the workflow, since the Go Makefile requires at least 80% coverage.

A shared target succeeds without running any commands if none of
the included languages implement it. This allows the workflow to
run `make validate` even in a project containing only Python.

### Publishing the result

GitHub discards the build output along with the runner. To [publish a
Python package](python.md#building-a-distribution) after merging a pull
request, create a separate release workflow.

- For a single job, run `make python/build` and publish the wheel and
  source distribution from `dist/`.
- For separate jobs, upload the contents of `dist/` as an artifact in
  the build job and download it in the publish job.

To give pytest access to the compiled Go command in the [Go and Python
functional test](polyglot.md#checking-the-two-greetings), install the
tools and run these steps in a single job in a separate workflow.

```sh
make depend
make build
make functional-tests
```

## Choosing a runner

To run the Go tests on a Mac, add `ADBR_BUILD_RUNNER` below the
existing include in the Makefile and regenerate the workflow. Editing
the Makefile alone won't work because GitHub chooses the runner before
Make starts.

```makefile
include .adbr/languages/golang/golang.mk

ADBR_BUILD_RUNNER := macos-latest
```

> Setup replaces `.github/workflows/build.yml` and `renovate.json`.
> Save any edits to those files before repeating setup.

```sh
make adbr/setup
git diff -- .github/workflows/build.yml
```

Check for `runs-on: macos-latest` in the build job and commit the
workflow and Makefile changes together.

Most projects use `ubuntu-latest` by default. Including
[Expo](expo.md#native-builds) switches the whole job to `macos-latest`
because the native builds need Xcode for iOS as well as the Android
SDK.

## Using another CI service

On a worker with the [prerequisites](installation.md#requirements)
installed (including GNU Make 4.4 or later), check out the project and
initialise its submodules at the recorded revisions.

```sh
git submodule update --init --recursive
```

Running `make adbr/update` here could [select a newer
revision](upgrades.md#updating-adbr) each time CI builds the same
commit.

1. Review the mise configuration before trusting it.
2. Run `mise install`.
3. Run the [build steps](#reproducing-a-build) in order. If the service
   starts a fresh shell for each step, put the tools on `PATH` in each
   shell.
