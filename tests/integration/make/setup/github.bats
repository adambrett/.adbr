#!/usr/bin/env bats

load ../../../test_helper.bash

@test "builds check out submodules without custom credentials" {
	# Given a consumer using the shared build workflow

	# When
	make adbr/setup

	# Then
	local workflow=.github/workflows/build.yml
	grep --quiet 'submodules: recursive' ".adbr/$workflow"
	grep --quiet 'persist-credentials: false' ".adbr/$workflow"
	run grep --extended-regexp '^[[:space:]]+(secrets|token):' "$workflow" ".adbr/$workflow"
	[[ $status == 1 ]]
}

@test "setup pins the caller to the checked out adbr revision" {
	# Given a consumer using the shared build workflow

	# When
	make adbr/setup

	# Then
	local workflow=.github/workflows/build.yml
	[[ -f "$workflow" && ! -L "$workflow" ]]
	local sha
	sha=$(git -C .adbr rev-parse HEAD)
	grep --fixed-strings "uses: adambrett/.adbr/.github/workflows/build.yml@$sha" "$workflow"
}

@test "the build uses setup from its own revision" {
	# Given a new project

	# When
	make adbr/setup

	# Then
	grep --fixed-strings 'uses: $/.github/actions/setup' .adbr/.github/workflows/build.yml
	[[ -f .adbr/.github/actions/setup/action.yml ]]
}
