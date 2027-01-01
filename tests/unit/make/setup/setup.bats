#!/usr/bin/env bats

load ../../../test_helper.bash

@test "setup replaces a locally edited workflow" {
	# Given
	make adbr/setup
	echo custom >.github/workflows/build.yml

	# When
	make adbr/setup

	# Then
	grep --quiet 'runs-on: ubuntu-latest' .github/workflows/build.yml
}

@test "setup replaces a locally edited Renovate config" {
	# Given
	echo custom >renovate.json

	# When
	make adbr/setup

	# Then
	grep --quiet 'config:recommended' renovate.json
}

@test "setup rejects a workflow symlink before writing any files" {
	# Given
	mkdir -p .github/workflows
	echo original >outside
	ln -s "$PWD/outside" .github/workflows/build.yml

	# When
	run make adbr/setup

	# Then
	[[ $status != 0 && -L .github/workflows/build.yml && ! -e .editorconfig && ! -e renovate.json ]]
	[[ $(<outside) == original ]]
}

@test "setup rejects a Renovate symlink before writing any files" {
	# Given
	mkdir -p .github/workflows
	echo original >outside
	ln -s "$PWD/outside" renovate.json

	# When
	run make adbr/setup

	# Then
	[[ $status != 0 && -L renovate.json && ! -e .editorconfig && ! -e .github/workflows/build.yml ]]
	[[ $(<outside) == original ]]
}

@test "setup refuses a symlinked workflow directory" {
	# Given
	mkdir .github outside
	ln -s "$PWD/outside" .github/workflows

	# When
	run make adbr/setup

	# Then
	[[ $status != 0 && ! -e outside/build.yml && ! -e renovate.json ]]
}

@test "setup creates an empty gitignore when missing" {
	# Given a project without a gitignore file

	# When
	make adbr/setup

	# Then
	[[ -f .gitignore && ! -s .gitignore ]]
}

@test "setup leaves the shared YAML configuration in adbr" {
	# Given a project without a local YAML configuration

	# When
	make adbr/setup

	# Then
	[[ ! -e .yamllint && ! -L .yamllint ]]
}

@test "setup preserves existing gitignore rules" {
	# Given
	echo ignored.yml >.gitignore

	# When
	make adbr/setup

	# Then
	[[ $(<.gitignore) == ignored.yml ]]
}
