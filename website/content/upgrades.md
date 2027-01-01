---
title: Upgrades
weight: 31
group: Maintenance
---

The project records a specific .adbr revision in its Git submodule.
After pulling an upgrade, check out the recorded revision. Use
`make adbr/update` only when selecting a newer revision for the
project.

## Checking out the recorded revision {#catching-up-with-your-team}

Save any changes inside `.adbr/` before running the following
command from the repository root.

```sh
git submodule update --init --recursive
mise config ls
```

The checkout includes the corresponding workflow and configuration
links. After reviewing and trusting any changes to the mise
configuration, run `mise install` followed by `make depend`.

## Updating .adbr

Start with a clean working tree, including the submodule. Check for
changes inside `.adbr/` with `git -C .adbr status --short`.

Push builds now use `main` instead of following the repository's
default branch. If the default branch has another name, set
[`ADBR_BUILD_BRANCH`](ci.md#choosing-the-push-branch) in the Makefile
before updating.

> Updating .adbr repeats setup, replacing `renovate.json` and
> `.github/workflows/build.yml`. Save any changes to those files
> first and keep custom jobs in a separate workflow.

```sh
make adbr/update
git diff --submodule=log
git status --short
```

The update fetches the latest commit on the remote branch configured
for `.adbr` and runs `make adbr/setup` using the new Makefiles.

The first upgrade from the reusable workflow replaces the call to
`adambrett/.adbr/.github/workflows/build.yml` with a checkout and
two local actions. Commit the regenerated workflow with the submodule.
Check the job name in any branch protection rules after the first run.

After that, changes to the [build steps](ci.md#workflow-revision)
take effect through the submodule alone.

If setup stops part way through, check `git status` and the current
submodule revision. Once the intended commit is checked out,
[resolve the setup error](troubleshooting.md#setup-refuses-a-file)
and resume with `make adbr/setup`.

### Changes to linked files {#picking-up-new-checks}

An upgrade can change the contents of a linked file without
changing the link in the project. In a Go project, `.golangci.yaml`
may enable checks that require a newer version of golangci-lint
even if the link is absent from `git diff`.

Check `git status` for new or removed links. Before installing the
tools and running the updated checks, review any changes to the mise
configuration and decide which files to trust.

```sh
mise install
make lint
```

After resolving any new findings, run [the remaining CI
checks](ci.md#reproducing-a-build) and commit the submodule reference,
configuration links and generated files together.

The supplied Renovate configuration groups mise tool updates, leaving
the .adbr submodule for a separate change.

### Reverting an upgrade {#going-back-a-version}

Revert the upgrade commit and follow the [checkout
instructions](#catching-up-with-your-team) to restore the previous
version in `.adbr/`. Reverting the reference alone can leave the newer
version checked out.

## Updating project dependencies

To try a newer version of pytest in the
[Go and Python project](polyglot.md#go-and-python), update the
Python dependencies and run both test suites.

```sh
make python/upgrade
make depend
make test
```

Review `git diff -- uv.lock` before committing, as
`make python/upgrade` updates every package in the lockfile, including
pytest. The Go module files (`go.mod` and `go.sum`) stay untouched.

To update both sets of dependencies without changing .adbr itself, run
`make upgrade` from the project root. In this project that runs both
`golang/upgrade` and `python/upgrade`.

| Target | Operation |
| --- | --- |
| `golang/upgrade` | Upgrade packages and test dependencies, tidy and refresh existing vendoring |
| `node/upgrade` | Run `npm update` |
| `expo/upgrade` | Align packages with the installed Expo SDK |
| `python/upgrade` | Refresh locked Python versions |
| `hugo/upgrade` | Update the site's modules if it has a `go.mod` |
| `packer/upgrade` | Initialise with plugin upgrades enabled |
| `terraform/upgrade` | Initialise with provider upgrades enabled |

Bash adds no steps to `make upgrade`.
