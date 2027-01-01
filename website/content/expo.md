---
title: Expo
weight: 11
group: Language guides
---

For an Expo app, include `expo.mk` on its own. It handles npm
installation and the scripts in `package.json`, so including
`node.mk` as well installs the dependencies twice and requires
an additional `build` script.

In an [Expo
application](https://docs.expo.dev/get-started/create-a-project/) with
`package.json` at the repository root, [add
.adbr](installation.md#adding-adbr) and create a `Makefile` alongside
the manifest.

```makefile
include .adbr/languages/expo/expo.mk
```

[Run setup and install the tools](installation.md#setting-up-the-project)
to get Node, Java, Maestro and Expo Doctor through mise.

## Starting the app

Install the project dependencies and start Metro, the JavaScript
bundler that serves the app during development.

```sh
make expo/depend
make expo/run
```

The `expo/depend` target installs the packages and checks that
they work with the project's Expo SDK.

1. npm installs dependencies with `npm ci` if `package-lock.json` or
   `npm-shrinkwrap.json` exists, otherwise with `npm install`.
2. `expo install --check` compares the installed versions with the
   project's Expo SDK.
3. Expo Doctor checks the project configuration.

If Expo reports incompatible versions, run `make expo/upgrade`. Review
the changes that `expo install --fix` makes to the manifest and
lockfile before repeating `make expo/depend`. To audit the npm packages
separately, run `make expo/audit`.

Press Ctrl+C to stop Metro. To start the app on a particular platform,
use `make expo/run-web` for a browser, or `make expo/run-ios` or
`make expo/run-android` for a device, simulator or emulator.

## Adding tests

Use Jest to check the text a component returns without starting a
simulator. The sample uses two new files, `App.tsx` and `app.test.js`.
If either exists, choose unused filenames and update the import,
`format` script and `collectCoverageFrom` below.

1. Follow [Expo's Jest installation
   instructions](https://docs.expo.dev/develop/unit-testing/) to
   install versions of Jest and jest-expo compatible with the project's
   SDK.
2. Include Prettier, TypeScript, ESLint and the Expo ESLint
   configuration in the project.
3. Merge these entries into `package.json`, keeping the existing
   scripts for running the app.

```json
{
  "scripts": {
    "format": "prettier --write App.tsx app.test.js",
    "test:unit": "jest --runInBand",
    "test:coverage": "jest --runInBand --coverage"
  },
  "jest": {
    "preset": "jest-expo",
    "modulePathIgnorePatterns": ["<rootDir>/.adbr/"],
    "collectCoverageFrom": ["App.tsx"],
    "coverageThreshold": { "global": { "lines": 80 } }
  }
}
```

Keep `.adbr/` in `modulePathIgnorePatterns` to prevent Jest from
running tests from the sample applications that .adbr uses to test the
framework.

Save the component in `App.tsx`. The test imports it directly, so an
Expo Router project needs no changes to its routes.

```tsx
import { Text } from "react-native";

export default function App() {
  return <Text>Hello</Text>;
}
```

Create `app.test.js` and check the text returned by `App`.

```js
import { expect, test } from "@jest/globals";
import App from "./App";

test("greets the caller", () => {
  expect(App().props.children).toBe("Hello");
});
```

Run the checks from the project root.

```sh
make all
make typecheck
make coverage
```

Jest measures only the files listed in `collectCoverageFrom`.
In this example, 100% line coverage applies to `App.tsx` alone.

To measure coverage for the entire application, include the
remaining source files in `collectCoverageFrom` and run
`make expo/coverage` again. Check that the report includes files
without tests and that `tsconfig.json` includes the same source
files for type checking.

### Scripts and checks {#which-scripts-do-i-need}

| Target | Command or script |
| --- | --- |
| `expo/fmt` | The `format` script |
| `expo/lint` | Expo lint with the cache disabled |
| `expo/typecheck` | The project's copy of `tsc` with `--noEmit` |
| `expo/unit-tests` | `test:unit` |
| `expo/integration-tests` | `test:integration` if defined |
| `expo/test` | Both sets of tests |
| `expo/coverage` | `test:coverage` |

As with [Node](node.md#which-scripts-run), configure the coverage
script to run both suites and exit with a non-zero status below the
minimum (80% of lines here, set by Jest's `coverageThreshold`).

## Native builds

The [GitHub Actions workflow](ci.md#choosing-a-runner) defaults to
`macos-latest` for Expo because building both apps requires a Mac
with Xcode, CocoaPods and the Android SDK.

Run `make expo/build` to build both release versions without launching
a device, or select one platform below. Each build replaces the
previous output for that platform.

| Target | Result |
| --- | --- |
| `expo/build-ios` | Release build for a generic device in `build/ios/` |
| `expo/build-android` | Release APKs in `build/android/` |

For an Android project without an `android/` directory, Expo
prebuild generates the native project before Gradle runs
`:app:clean` and `:app:assembleRelease`.

[Cleaning the build](cleanup.md) preserves native project sources,
including files generated by Expo. After `make expo/clean-all`,
run `make depend` to reinstall the npm packages removed along
with the outputs, coverage and caches.

### Testing on a device

A Maestro flow describes a sequence of actions to perform on a
device, such as launching the app and tapping a button. The
`expo/functional-tests` target runs the project's flows against
an app already installed on the device.

1. Start the device and install the application.
2. Create a `.maestro/` directory at the project root and save each
   flow there as a `.yaml` or `.yml` file.
3. Run `make expo/functional-tests`.

If no test starts, check the directory and file extensions first.
Without a matching flow file, the target skips `maestro test .maestro`.
