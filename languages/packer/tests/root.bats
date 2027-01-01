#!/usr/bin/env bats

load ../../../tests/language

setup() {
	init_project "$BATS_TEST_TMPDIR" packer
	echo 'PACKER_ROOT := images' >>Makefile
	mkdir images
	cp -R "$BATS_TEST_DIRNAME/../fixtures/valid/." images/
}

@test "Packer initialises and validates the selected template" {
	# Given
	make depend

	# When
	run make validate

	# Then
	[[ $status == 0 ]]
}

@test "Packer upgrade detects a broken template in the selected directory" {
	# Given
	cp "$BATS_TEST_DIRNAME/../fixtures/invalid/invalid.pkr.hcl" images/

	# When
	run make upgrade

	# Then
	[[ $status != 0 && $output == *invalid.pkr.hcl* ]]
}

@test "Packer formats and checks only the selected directory" {
	# Given
	local source="$BATS_TEST_DIRNAME/../fixtures/unformatted/main.pkr.hcl"
	cp "$source" .
	cp "$source" images/

	# When
	make fmt packer/lint

	# Then
	cmp "$source" main.pkr.hcl
	cmp "$BATS_TEST_DIRNAME/../fixtures/valid/main.pkr.hcl" images/main.pkr.hcl
}

@test "Packer builds the selected template with paths relative to its directory" {
	# Given a null builder that writes a manifest

	# When
	make packer/build-image

	# Then
	[[ -s images/manifest.json && ! -e manifest.json ]]
}

@test "Packer refuses to format outside the project" {
	# Given
	local other="$BATS_FILE_TMPDIR/other"
	mkdir "$other"
	ln -s "$other" external

	# When
	run make PACKER_ROOT=external fmt

	# Then
	[[ $status != 0 ]]
}
