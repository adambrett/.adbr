#!/usr/bin/env bats

load ../../../tests/language

@test "The Packer project passes all supported stages" {
	# Given
	use_fixture
	make depend

	# When
	check_project

	# Then the shared build target succeeds
	make build
}

@test "Packer upgrade reports an invalid template" {
	# Given
	echo 'packer {' >broken.pkr.hcl

	# When
	run make upgrade

	# Then
	[[ $status != 0 && $output == *broken.pkr.hcl* ]]
}

@test "Packer lint rejects unformatted source" {
	# Given
	use_fixture unformatted

	# When
	run make lint

	# Then
	[[ $status != 0 && $output == *main.pkr.hcl* ]]
}

@test "Packer fmt produces source that passes lint" {
	# Given
	use_fixture unformatted

	# When
	make fmt

	# Then
	make lint
}

@test "Packer lint checks nested modules" {
	# Given
	use_fixture
	mkdir -p "nested module" .packer.d/plugins
	local source="$BATS_TEST_DIRNAME/../fixtures/unformatted/main.pkr.hcl"
	cp "$source" "nested module/"
	cp "$source" .packer.d/plugins/

	# When
	run make packer/lint

	# Then
	[[ $status != 0 && $output == *"nested module/main.pkr.hcl"* ]]
}

@test "Packer formats nested source and skips hidden dependencies" {
	# Given
	use_fixture
	mkdir -p "nested module" .packer.d/plugins
	local source="$BATS_TEST_DIRNAME/../fixtures/unformatted/main.pkr.hcl"
	cp "$source" "nested module/"
	cp "$source" .packer.d/plugins/

	# When
	make packer/fmt packer/lint

	# Then
	cmp "$source" .packer.d/plugins/main.pkr.hcl
	cmp "$BATS_TEST_DIRNAME/../fixtures/valid/main.pkr.hcl" "nested module/main.pkr.hcl"
}

@test "validation rejects an invalid Packer template" {
	# Given
	use_fixture invalid

	# When
	run make validate

	# Then
	[[ $status != 0 && $output == *invalid.pkr.hcl* ]]
}

@test "Packer skips image creation during a normal build" {
	# Given a Packer project

	# When
	run make PACKER=false build

	# Then
	[[ $status == 0 && -z $output ]]
}

@test "Packer builds an image on explicit request" {
	# Given
	use_fixture

	# When
	make packer/build-image

	# Then
	[[ -s manifest.json ]]
}

@test "Packer propagates dependency installation failures" {
	# Given a new project

	# When
	run make PACKER=false depend

	# Then
	[[ $status != 0 ]]
}
