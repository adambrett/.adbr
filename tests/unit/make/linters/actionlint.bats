#!/usr/bin/env bats

load ../../../test_helper.bash

@test "lint-actions skips a project without GitHub Actions" {
	# Given no .github directory

	# When
	run make lint-actions

	# Then
	[[ $status == 0 ]]
}

@test "lint-actions skips an empty workflows directory" {
	# Given
	mkdir -p .github/workflows

	# When
	run make lint-actions

	# Then
	[[ $status == 0 ]]
}

@test "actionlint rejects a workflow without jobs" {
	# Given
	mkdir -p .github/workflows
	echo 'on: push' >.github/workflows/build.yml

	# When
	run make lint-actions

	# Then
	[[ $status != 0 && $output == *build.yml*jobs* ]]
}

@test "zizmor rejects an unpinned action in a valid workflow" {
	# Given
	mkdir -p .github/workflows
	cat >.github/workflows/build.yaml <<'YAML'
on: push
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
YAML

	# When
	run make lint-actions

	# Then
	[[ $status != 0 && $output == *unpinned-uses*build.yaml* ]]
}

@test "zizmor checks composite actions without a workflow" {
	# Given
	mkdir -p .github/actions/setup
	cat >.github/actions/setup/action.yml <<'YAML'
name: Setup
description: Prepare the checkout
runs:
  using: composite
  steps:
    - uses: actions/checkout@v4
YAML

	# When
	run make lint-actions

	# Then
	[[ $status != 0 && $output == *unpinned-uses*action.yml* ]]
}

@test "lint-actions rejects malformed action metadata alongside a valid workflow" {
	# Given
	mkdir -p .github/workflows .github/actions/setup
	cat >.github/workflows/build.yml <<'YAML'
on: push
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - run: make build
YAML
	echo 'runs: invalid' >.github/actions/setup/action.yaml

	# When
	run make lint-actions

	# Then
	[[ $status != 0 && $output == *action.yaml* ]]
}

@test "lint-actions skips documentation without action metadata" {
	# Given
	mkdir -p .github/actions
	touch .github/actions/README.md

	# When
	run make lint-actions

	# Then
	[[ $status == 0 ]]
}
