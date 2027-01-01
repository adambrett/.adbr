#!/usr/bin/env bats

load ../../../test_helper.bash

@test "builds check out submodules without custom credentials" {
	# Given a consumer using the shared build workflow

	# When
	make adbr/setup

	# Then
	local workflow=.github/workflows/build.yml
	grep --quiet 'submodules: recursive' "$workflow"
	grep --quiet 'persist-credentials: false' "$workflow"
	run grep --extended-regexp '^[[:space:]]+(secrets|token):' "$workflow"
	[[ $status == 1 ]]
}

@test "the consumer runs the setup and build actions from its submodule" {
	# Given a consumer using the shared build workflow

	# When
	make adbr/setup

	# Then
	local workflow=.github/workflows/build.yml
	[[ -f "$workflow" && ! -L "$workflow" ]]
	local action
	for action in setup build; do
		grep --fixed-strings "uses: ./.adbr/.github/actions/$action" "$workflow"
		[[ -f ".adbr/.github/actions/$action/action.yml" ]]
	done
	make lint-actions
}

@test "the reusable workflow runs both actions from its own revision" {
	# Given a new project

	# When
	make adbr/setup

	# Then
	grep --fixed-strings 'uses: $/.github/actions/setup' .adbr/.github/workflows/build.yml
	grep --fixed-strings 'uses: $/.github/actions/build' .adbr/.github/workflows/build.yml
}
