#!/usr/bin/env bats

load ../../../test_helper.bash

@test "the generated workflow requests read access to repository contents" {
	# Given the default workflow template

	# When
	make adbr/setup/workflow

	# Then
	grep --quiet 'contents: read' .github/workflows/build.yml
}

@test "the generated workflow checks the default branch for pushes" {
	# Given the default workflow template

	# When
	make adbr/setup/workflow

	# Then
	grep --quiet 'github.event.repository.default_branch' .github/workflows/build.yml
}

@test "the framework builds pull requests and limits branch pushes to main" {
	local workflow=.adbr/.github/workflows/build.yml
	grep -Fxq '  pull_request:' "$workflow"
	grep -Fxq '    branches: [main]' "$workflow"
}

@test "framework and generated builds cancel only older runs of the same pull request" {
	# Given the default workflow template

	# When
	make adbr/setup/workflow

	# Then
	local workflow
	for workflow in .adbr/.github/workflows/build.yml .github/workflows/build.yml; do
		grep -Fq "group: \${{ github.workflow }}-\${{ github.event.number || github.run_id }}" "$workflow"
		grep -Fq "cancel-in-progress: \${{ github.event_name == 'pull_request' }}" "$workflow"
	done
}

@test "setup keeps unrelated workflows" {
	# Given
	mkdir -p .github/workflows
	echo 'custom deploy' >.github/workflows/deploy.yml

	# When
	make adbr/setup

	# Then
	[[ $(<.github/workflows/deploy.yml) == 'custom deploy' ]]
}

@test "setup preserves a custom runner label" {
	# Given a runner label containing a slash

	# When
	make ADBR_BUILD_RUNNER=linux/arm64 adbr/setup

	# Then
	grep --fixed-strings 'runs-on: linux/arm64' .github/workflows/build.yml
}

@test "workflow setup leaves Renovate configuration absent" {
	# Given a project with no generated files

	# When
	make adbr/setup/workflow

	# Then
	[[ -f .github/workflows/build.yml && ! -e renovate.json ]]
}

@test "failed workflow substitution preserves the existing workflow" {
	# Given
	mkdir -p .github/workflows
	echo custom >.github/workflows/build.yml

	# When
	run make ENVSUBST=false adbr/setup/workflow

	# Then
	[[ $status != 0 && $(<.github/workflows/build.yml) == custom ]]
}
