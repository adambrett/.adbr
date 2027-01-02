---
title: Node
weight: 14
group: Language guides
---

For `make node/unit-tests`, the Node Makefile calls a script named
`test:unit`. Define that script in `package.json` with the project's
usual test command.

[Add the submodule](installation.md#adding-adbr), put the following
line in the project `Makefile` and [run setup](installation.md#setting-up-the-project).

```makefile
include .adbr/languages/node/node.mk
```

Setup leaves `package.json` alone. For an existing application,
[check the script names](#which-scripts-run) before running the
build.

## A small package

Create a `package.json` that uses the built-in Node test runner
and copies a single JavaScript file into `dist/` during the build.

<!-- rumdl-disable MD013 -->

```json
{
  "name": "hello",
  "version": "1.0.0",
  "private": true,
  "scripts": {
    "format": "prettier --write message.js message.test.js",
    "lint": "node --check message.js && prettier --check message.js message.test.js",
    "test:unit": "node --test message.test.js",
    "test:coverage": "node --test --experimental-test-coverage --test-coverage-include=message.js --test-coverage-lines=80 message.test.js",
    "build": "mkdir -p dist && cp message.js dist/"
  },
  "devDependencies": {
    "prettier": "^3.0.0"
  }
}
```

<!-- rumdl-enable MD013 -->

Save the function in `message.js`.

```js
module.exports = (name) => "Hello " + name;
```

Create `message.test.js` with a test for the greeting.

```js
const test = require("node:test");
const assert = require("node:assert/strict");
const message = require("./message");

test("greets the caller", () => {
  assert.equal(message("Sam"), "Hello Sam");
});
```

Run `make depend` to install Prettier under `node_modules/.bin/`,
where the `format` script can find it.

To run the unit test, use either of the following commands.

```sh
npm run test:unit
make node/unit-tests
```

Format the files and run the full build.

```sh
make fmt
make all
```

To display the npm commands that Make runs for both test suites,
use `make VERBOSE=true node/test`.

```sh
npm run test:unit
npm run --if-present test:integration
```

While `test:unit` is required, the `--if-present` option allows
projects without integration tests to omit `test:integration`.
If the script exists and exits with a non-zero status, npm reports
the error and `make test` fails.

## Package scripts {#which-scripts-run}

Check the names under `scripts` in `package.json` against the table
below and [add an alias](#using-existing-scripts) for any that differ.

| Target | Package script |
| --- | --- |
| `node/fmt` | `format` |
| `node/lint` | `lint` |
| `node/typecheck` | `typecheck` if present |
| `node/unit-tests` | `test:unit` |
| `node/integration-tests` | `test:integration` if present |
| `node/functional-tests` | `test:e2e` if present |
| `node/coverage` | `test:coverage` |
| `node/build` | `build` after clearing `dist/` |

### Test coverage

The `node/test` target calls each suite separately. Since
`make coverage` calls only `test:coverage`, configure that script
to run both suites and measure all source files, including those
without tests.

The example in `package.json` passes two coverage options to Node's
built-in test runner.

- `--test-coverage-include=message.js` selects the file to measure.
- `--test-coverage-lines=80` sets the minimum line coverage.
  Without a threshold, Node can report 30% coverage and still
  exit successfully.

### Type checking

For a workspace, define a root `typecheck` script that checks each
package. For example, use `"typecheck": "pnpm -r typecheck"` when each
package has its own script. A failing script stops the check.

Without that script, `make node/typecheck` runs the local copy of
`tsc` with `--noEmit` if the root contains `tsconfig.json`. Install
`typescript` as a development dependency for this fallback. With
neither a script nor a root configuration, the check does nothing.

### Using existing scripts

If the existing `npm test` command runs only unit tests, keep it for
[comparison](migration.md#match-the-old-behaviour) and add this alias
under `scripts` in `package.json`.

```json
"test:unit": "npm test"
```

If `npm test` already runs both suites, assigning it to `test:unit`
would run the integration tests twice. For projects with separate
`unit` and `integration` scripts, give each suite its own alias.

```json
"test:unit": "npm run unit",
"test:integration": "npm run integration"
```

Compare `npm test` with `make node/test`. For a project with 30 unit
tests and 10 integration tests, look for both counts in the output.

- If only 30 tests run, check the spelling of `test:integration`.
  Without that alias, npm skips the optional suite even though
  `integration` exists.
- If a script has a different name, change the command after `npm run`
  to match.

## Dependencies and outputs

The Node toolchain includes npm and pnpm. Make selects the package
manager for scripts, installs, audits and upgrades from the root
lockfile. Run `make VERBOSE=true node/depend` to see the install command.

| Project files | Install command |
| --- | --- |
| `package-lock.json` or `npm-shrinkwrap.json` | `npm ci` |
| `pnpm-lock.yaml` | `pnpm install --frozen-lockfile` |
| No lockfile | `npm install` |

To start a new pnpm project without a lockfile, run
`make NPM=pnpm depend` once. Commit the resulting lockfile.
If both npm and pnpm lockfiles exist, `make depend` stops before
installing. Keep only the lockfile for the intended package manager.
Do not override `NPM` with npm when a pnpm lockfile exists.

Use `make node/audit` to check dependencies and `make node/upgrade`
to update them. The [shared linters](targets.md#checking-somebody-elses-spelling)
skip generated dependencies and outputs even in nested packages.

> `make build` clears `dist/` before calling the build script.
> Save any [Python distributions](polyglot.md#two-builds-one-directory)
> or other files in that directory first.

After `make build`, check for `dist/message.js` in the greeting package
or the output specified by the project's own `build` script.

| Target | What it removes |
| --- | --- |
| `node/clean` | `dist/` and `coverage/` |
| `node/clean-modules` | `node_modules/` |
| `node/clean-all` | Both the build output and the installed packages |
