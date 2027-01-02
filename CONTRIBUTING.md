# Contributing to .adbr

Start with the [engineering principles](docs/principles.md) and the
[decision log](docs/adr/README.md). Explain which project needs the change
and what the developer should observe.

## Pull Requests

1. Fork the repository.
2. Create a new branch for each feature or improvement.
3. Send a pull request from each feature branch.

## Style Guide

This project uses shfmt through `make fmt` and ShellCheck through
`make lint`. If you notice style issues, please send a patch via pull request.

## Tests

In .adbr's own checkout, `make test` locally runs the framework tests and every
language suite. Set `ADBR_LANGUAGE_TESTS` to a space-separated list to
limit the language suites. An empty list runs only the framework tests.

```sh
mise install
ADBR_LANGUAGE_TESTS=golang make test
ADBR_LANGUAGE_TESTS="golang bash" make test
ADBR_LANGUAGE_TESTS="" make test
```

Each suite uses its own mise configuration. A full run includes Expo,
which requires a Mac with the iOS and Android toolchains. The same
selection applies to `make all` and `make unit-tests`.

With `CI=true`, .adbr's own `make test` runs only the framework tests by
default. Set `ADBR_LANGUAGE_TESTS` to select suites explicitly. GitHub Actions
uses `make print-ADBR_LANGUAGES` to run each language in a separate job.
Consumer projects always run the tests for their selected languages.

## Adding a language

Keep `languages/<name>/<name>.mk`, its mise configuration, `tests/` and
`fixtures/valid` together. When two languages pin the same tool, update
both versions together. Renovate groups mise updates by tool across languages.
The framework tests check that the pins agree.

Put a project dotfile in the language directory with a `dot-` prefix.
GNU Stow links `dot-foorc` as `.foorc` when the project selects that language.
Keep mise files under `.config/mise/conf.d/`.

Register dependency directories alongside `ADBR_LANGUAGES` in the language
Makefile. For example, `ADBR_LINT_EXCLUDES += vendor/**` tells the shared
linters, Ruff and ty to skip the root `vendor/` directory. Register
`ADBR_SECRET_EXCLUDES += vendor` separately if the secret scanner should
skip it too. Never derive secret exclusions from lint patterns.
If a path depends on project settings, add its validation target as a
prerequisite of `adbr/check-lint-excludes`. Each target that reads
either exclusion list depends on that target. Check the native formatters
too. Each tool decides which ignore files it honours.

Cover 100% of changed behaviour, including failures that should stop a shared
target. Tests install dependencies where needed. Node and Expo share an
installation within each suite. Tests that change files get isolated copies.
Each additional fixture supplies only the files that change. The vulnerable
npm fixture is for auditing the lockfile only. Never install its dependencies.

## Documentation

Edit the consumer guides in `website/content/`. Run `make hugo/run` from
the repository root to preview drafts at <http://localhost:1313/>.
`make lint` checks the site for warnings and `make build` writes the
published site to `website/public/`. Name each language guide after its
language directory so the framework tests can find it.

The layouts, styles and search script live in
[Hugo Docs Hub](https://github.com/adambrett/hugo-docs-hub).
Run `make hugo/upgrade` from the repository root to update the theme.
Review and commit `website/go.mod` and `website/go.sum` together.

### Writing a guide

- Open with the task or the behaviour of the target. Omit rhetorical
  questions, anecdotes and previews of what the guide will cover.
  Name the file and working directory before a command needs them.
- Introduce the project's own targets, scripts and paths before using
  them. Explain what .adbr supplies and when to skip an optional step.
- Give instructions in the imperative. Describe behaviour in the third
  person and present tense. Omit first-person commentary. Reserve “you”
  for reader context and troubleshooting.
- Use one example throughout the guide. Explain the default before
  showing how to change it. Describe failures alongside the relevant
  command without asking readers to break a working project.
- Show the bit of output that matters. Use `$` for a command when you mix
  it with output. Leave prompts out of blocks meant for copying.
- Put a warning before the command that can lose work. Name the files at
  risk and tell the reader how to keep them.
- Keep lists of targets and defaults in the reference. Link to the
  relevant section from the example. Cut introductions that repeat the
  heading and conclusions that repeat the example.
- Try the instructions in a clean project. If the example depends on
  something you have installed or a file you forgot to mention, fix it.
