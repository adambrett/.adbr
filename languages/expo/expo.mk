ifndef ADBR_LOADED
include .adbr/make/adbr.mk
endif

ADBR_LANGUAGES       += expo
ADBR_LINT_EXCLUDES   += node_modules/**
ADBR_SECRET_EXCLUDES += node_modules

# Variables
ADBR_BUILD_RUNNER ?= macos-latest

# Applications
EXPO        ?= ./node_modules/.bin/expo
EXPO_DOCTOR ?= expo-doctor
MAESTRO     ?= maestro
GRADLE      ?= ./android/gradlew
NPM         ?= npm
TSC         ?= ./node_modules/.bin/tsc

# Helpers
.PHONY: expo/run
expo/run: ## Start Metro
	$(EXPO) start

.PHONY: expo/run-ios
expo/run-ios: ## Run on iOS
	$(EXPO) run:ios

.PHONY: expo/run-android
expo/run-android: ## Run on Android
	$(EXPO) run:android

.PHONY: expo/run-web
expo/run-web: ## Run on the web
	$(EXPO) start --web

fmt: expo/fmt

.PHONY: expo/fmt
expo/fmt:
	$(NPM) run format

# Dependencies
depend: expo/depend

.PHONY: expo/depend
expo/depend: ## Install and verify Expo dependencies
	if [[ -f package-lock.json || -f npm-shrinkwrap.json ]]; then $(NPM) ci; else $(NPM) install; fi
	$(EXPO) install --check
	$(EXPO_DOCTOR)

upgrade: expo/upgrade

.PHONY: expo/upgrade
expo/upgrade:
	$(EXPO) install --fix

# Linting
lint: expo/lint

.PHONY: expo/lint
expo/lint:
	$(EXPO) lint --no-cache

typecheck: expo/typecheck

.PHONY: expo/typecheck
expo/typecheck:
	$(TSC) --noEmit

audit: expo/audit

.PHONY: expo/audit
expo/audit:
	$(NPM) audit

# Testing
test: expo/test

.PHONY: expo/test
expo/test: expo/unit-tests expo/integration-tests ## Run Expo tests

unit-tests: expo/unit-tests

.PHONY: expo/unit-tests
expo/unit-tests:
	$(NPM) run test:unit

integration-tests: expo/integration-tests

.PHONY: expo/integration-tests
expo/integration-tests:
	$(NPM) run --if-present test:integration

functional-tests: expo/functional-tests

.PHONY: expo/functional-tests
expo/functional-tests:
ifneq ($(wildcard .maestro/*.yaml .maestro/*.yml),)
	$(MAESTRO) test .maestro
else
	echo "No functional tests found"
endif

coverage: expo/coverage

.PHONY: expo/coverage
expo/coverage:
	$(NPM) run test:coverage

# Building
build: expo/build

.PHONY: expo/build
expo/build: expo/build-ios expo/build-android ## Build both native applications

.PHONY: expo/build-ios
expo/build-ios: ## Build iOS without launching a device
	[[ ! -L build ]] || { echo "Refusing linked build directory" >&2; exit 1; }
	rm -rf -- ./build/ios
	$(EXPO) run:ios --configuration Release --device generic --output ./build/ios

.PHONY: expo/build-android
expo/build-android: ## Build Android without launching a device
	[[ ! -L build ]] || { echo "Refusing linked build directory" >&2; exit 1; }
	rm -rf -- ./build/android
	if [[ ! -d android ]]; then $(EXPO) prebuild --platform android --no-install; fi
	NODE_ENV=production $(GRADLE) --project-dir android :app:clean :app:assembleRelease
	mkdir -p ./build/android
	cp ./android/app/build/outputs/apk/release/*.apk ./build/android/

# Cleaning
clean: expo/clean

.PHONY: expo/clean
expo/clean: ## Remove Expo coverage and native build outputs
	rm -rf -- ./build ./coverage
	if [[ ! -L ios ]]; then rm -rf -- ./ios/build; fi
	if [[ ! -L android ]]; then rm -rf -- ./android/build; fi
	if [[ ! -L android && ! -L android/app ]]; then rm -rf -- ./android/app/build; fi

.PHONY: expo/clean-cache
expo/clean-cache: ## Remove Expo and Gradle caches
	rm -rf -- ./.expo
	if [[ ! -L android ]]; then rm -rf -- ./android/.gradle; fi

.PHONY: expo/clean-modules
expo/clean-modules: ## Remove installed npm dependencies
	rm -rf -- ./node_modules

clean-all: expo/clean-all

.PHONY: expo/clean-all
expo/clean-all: expo/clean expo/clean-cache expo/clean-modules
