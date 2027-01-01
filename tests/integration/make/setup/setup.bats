#!/usr/bin/env bats

load ../../../test_helper.bash

@test "parallel setup stops before writing when Renovate has a dangling link" {
	# Given
	ln -s missing renovate.json

	# When
	run make --jobs=4 adbr/setup

	# Then
	[[ $status != 0 && ! -e .github && ! -e .editorconfig && -L renovate.json ]]
}

@test "parallel setup stops before writing when EditorConfig is a local file" {
	# Given
	echo local >.editorconfig

	# When
	run make --jobs=4 adbr/setup

	# Then
	[[ $status != 0 && ! -e .github && ! -e renovate.json && $(<.editorconfig) == local ]]
}

@test "a failed workflow leaves Renovate and gitignore untouched even under parallel make" {
	# Given
	echo original >renovate.json

	# When
	run make -j4 ENVSUBST=false adbr/setup

	# Then
	[[ $status != 0 && $(<renovate.json) == original && ! -e .gitignore ]]
}
