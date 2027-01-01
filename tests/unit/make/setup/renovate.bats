#!/usr/bin/env bats

load ../../../test_helper.bash

@test "setup creates a regular Renovate file with recommended defaults" {
	# Given no existing Renovate configuration

	# When
	make adbr/setup

	# Then
	[[ -f renovate.json && ! -L renovate.json ]]
	grep --quiet 'config:recommended' renovate.json
}

@test "setup preserves alternate Renovate configuration" {
	# Given
	echo '{}' >.renovaterc

	# When
	make adbr/setup

	# Then
	[[ -f renovate.json && $(<.renovaterc) == '{}' ]]
}

@test "setup preserves package metadata" {
	# Given
	echo '{"renovate":{}}' >package.json

	# When
	make adbr/setup

	# Then
	[[ -f renovate.json && $(<package.json) == '{"renovate":{}}' ]]
}

@test "Renovate setup leaves the workflow untouched" {
	# Given
	mkdir -p .github/workflows
	echo custom >.github/workflows/build.yml

	# When
	make adbr/setup/renovate

	# Then
	[[ -f renovate.json && $(<.github/workflows/build.yml) == custom ]]
}

@test "missing Renovate template preserves the existing configuration" {
	# Given
	echo custom >renovate.json
	unlink .adbr
	mkdir .adbr
	cp -R "$BATS_TEST_DIRNAME/../../../.."/{make,languages} .adbr/
	git init --quiet .adbr

	# When
	run make adbr/setup/renovate

	# Then
	[[ $status != 0 && $(<renovate.json) == custom ]]
}
