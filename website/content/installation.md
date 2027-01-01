---
title: Installation
weight: 2
group: Getting started
---

Install the [prerequisites](#requirements) once per development
machine. Each project specifies its own tools and versions in mise,
so two Go projects can use different releases of Go and golangci-lint
on the same machine.

For an existing .adbr checkout, follow [Joining a
project](#joining-a-project). Otherwise, start with [Adding
.adbr](#adding-adbr).

## Requirements

Install Git, [mise](https://mise.jdx.dev/getting-started.html)
and the following tools.

| Tool | Version |
| --- | --- |
| GNU Make | 4.4 or later |
| Bash | 4 or later |
| GNU Stow | 2.3 or later |

The Makefiles also use GNU coreutils, diffutils, findutils, gawk,
GNU grep and `envsubst` (part of gettext).

### macOS

Install the prerequisites with Homebrew.

```sh
brew install git bash make stow coreutils diffutils findutils gawk \
    grep gettext mise
```

Compare `make --version` with `gmake --version`. If the first
command reports GNU Make 3.81, the shell still finds the macOS
copy because Homebrew installs GNU Make as `gmake`.

Homebrew uses the same prefix for several GNU utilities and
provides the unprefixed names the Makefiles expect in each tool's
`libexec/gnubin` directory.

Add the following to the shell startup file (`~/.zshrc` for zsh)
to put those directories first on `PATH`.

```sh
prefix=$(brew --prefix)
export PATH="$prefix/bin:$prefix/opt/gettext/bin:$PATH"
for tool in coreutils diffutils findutils gawk grep make; do
    export PATH="$prefix/opt/$tool/libexec/gnubin:$PATH"
done
```

### Debian and Ubuntu

Install the system packages with apt.

```sh
sudo apt-get update
sudo apt-get install git bash make stow coreutils diffutils findutils \
    gawk grep gettext
```

Follow the [mise installation instructions](https://mise.jdx.dev/getting-started.html)
to install mise separately.

### Checking your installation

[Activate mise](https://mise.jdx.dev/getting-started.html) in the
shell, open a new terminal and check the installed versions.

```sh
make --version
bash --version
mv --version
stow --version
mise --version
```

Check that `mv --version` reports GNU coreutils. On macOS, if it
reports an illegal option, [update the search path](#macos) before
running `make adbr/setup`.

Upgrade GNU Make before continuing if the distribution supplies an
older version than 4.4. The build relies on `.WAIT` (introduced in 4.4)
to keep parallel test jobs from starting while dependencies are still
installing.

## Joining a project

Pass `--recurse-submodules` to `git clone` to fetch the version
of .adbr recorded in the project. For an existing checkout with
an empty `.adbr/` directory, run the following from the repository
root instead.

```sh
git submodule update --init --recursive
```

The language includes in the project's Makefile determine which
toolchains to install. For a [Go application with a Python
package](polyglot.md#go-and-python), look for three files under
`.config/mise/conf.d/`.

| File | Tools |
| --- | --- |
| `00-adbr.toml` | Shared tools for [repository checks](targets.md#repository-checks) |
| `10-adbr-golang.toml` | Go, golangci-lint, govulncheck and go-test-coverage |
| `10-adbr-python.toml` | Python and uv |

Check the configuration before installing the tools.

1. Run `mise config ls` to list the configuration files.
2. Review the files, including any tasks the project defines.
3. If mise asks for confirmation, run `mise trust` followed by
   the path to each reviewed file.

Install the tools and run the first build.

```sh
mise install
make
```

In this project, `mise install` installs both toolchains. The
default target (`make all`) downloads the Go modules, creates the
Python virtual environment from `uv.lock` and runs the linters and
the unit and integration tests for both languages.

After editing the Python code, run `make python/test` to repeat
just those tests. Use `make test` for both suites or `make help`
to list the available targets.

## Adding .adbr

Create an empty Git repository or skip these commands when [migrating
an existing project](migration.md).

```sh
mkdir my-project
cd my-project
git init
```

From the project root, add .adbr as a Git submodule.

```sh
git submodule add https://github.com/adambrett/.adbr.git .adbr
```

Keep the final `.adbr` argument so that Git checks out the submodule
where the Makefiles expect to find it.

Create `Makefile` alongside `.adbr/` using the include from the
appropriate language guide. A Go project requires only the following
line.

```makefile
include .adbr/languages/golang/golang.mk
```

Each [language include](_index.md#where-to-begin) also supplies the
shared targets.

For a repository containing only Markdown, such as the source for a
book, include the shared Makefile on its own to get the spelling and
Markdown checks.

```makefile
include .adbr/make/adbr.mk
```

## Setting up the project

> Every run of `make adbr/setup` replaces `.github/workflows/build.yml`
> and `renovate.json`. Save any custom Renovate rules and move jobs
> that need to survive setup to a separate workflow first.

```sh
make adbr/setup
git status --short
```

Setup uses GNU Stow to link configuration files into the project.
To inspect the link for `.editorconfig`, run the following command.

```sh
ls -l .editorconfig
```

The link points to a file inside `.adbr/`. Updating the submodule
can therefore change the indentation rules without changing the
link itself.

> Editing `.editorconfig` through this link modifies the file
> in the submodule.

The language includes determine which additional files setup links.
The project supplies its own source code, tests and manifests such
as `go.mod` and `pyproject.toml`.

| File | Where it comes from |
| --- | --- |
| `.config/mise/conf.d/00-adbr.toml` | Tools shared by all projects |
| `.config/mise/conf.d/10-adbr-*.toml` | One set of tools for each language |
| `.shellcheckrc` | Bash's ShellCheck settings |
| `.golangci.yaml` | Go's linters and formatters |

For additional tools, keep a separate `mise.toml` in the project
root. [Review the mise configuration](#joining-a-project) before
trusting it, then install the tools and check the available targets.

```sh
mise install
make print-ADBR_LANGUAGES
make help
```

Compare the output of `make print-ADBR_LANGUAGES` and `make help` with
the includes in the Makefile.

- For Go, look for `ADBR_LANGUAGES = golang` and `golang/test`.
  Continue with [Your first package](golang.md#your-first-package) to
  create the module and run its first test.
- For Python, look for `ADBR_LANGUAGES = python` and `python/test`,
  then [create the environment](python.md#creating-the-environment)
  from `pyproject.toml`.

## Committing the setup

Setup creates `.gitignore` if necessary. Add patterns for the project's
[build outputs](cleanup.md) to `.gitignore` before staging the setup
files.

- For Go, ignore `bin/` and `cover.out`.
- For Python, ignore `.venv/`, `.coverage` and `dist/`.

```sh
git add .gitmodules .adbr Makefile .gitignore .editorconfig
git add .config/mise/conf.d/*-adbr*.toml
git add .github/workflows/build.yml renovate.json
git diff --cached --stat
```

For Bash or Go, stage `.shellcheckrc` or `.golangci.yaml` as well.
Review the diff and commit the links, workflow, Renovate configuration,
`.gitignore`, Makefile and submodule together so that a fresh clone
needs only the [checkout steps](#joining-a-project).

After adding or removing a language, run `make adbr/setup` to refresh
the links and remove obsolete ones, then `mise install` to install any
additional tools.
