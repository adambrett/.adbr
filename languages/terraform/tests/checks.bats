#!/usr/bin/env bats

load ../../../tests/language

@test "The Terraform project passes all supported stages" {
	# Given
	use_fixture
	make depend

	# When
	check_project

	# Then the shared build target succeeds
	make build
}

@test "Terraform upgrade installs a new local module" {
	# Given
	mkdir example
	touch example/main.tf
	echo 'module "example" { source = "./example" }' >main.tf

	# When
	make upgrade

	# Then
	tofu validate
}

@test "Terraform lint rejects unformatted source" {
	# Given
	use_fixture unformatted
	make depend

	# When
	run make lint

	# Then
	[[ $status != 0 && $output == *main.tf* ]]
}

@test "Terraform fmt produces source that passes lint" {
	# Given
	use_fixture unformatted
	make depend

	# When
	make fmt

	# Then
	make lint
}

@test "Terraform lint checks nested modules" {
	# Given
	use_fixture
	mkdir -p "nested module" .terraform/modules/example
	local source="$BATS_TEST_DIRNAME/../fixtures/unformatted/main.tf"
	cp "$source" "nested module/"
	cp "$source" .terraform/modules/example/

	# When
	run make terraform/lint

	# Then
	[[ $status != 0 && $output == *"nested module/main.tf"* ]]
}

@test "Terraform formats nested source and skips hidden dependencies" {
	# Given
	use_fixture
	mkdir -p "nested module" .terraform/modules/example
	local source="$BATS_TEST_DIRNAME/../fixtures/unformatted/main.tf"
	cp "$source" "nested module/"
	cp "$source" .terraform/modules/example/

	# When
	make terraform/fmt terraform/lint

	# Then
	cmp "$source" .terraform/modules/example/main.tf
	cmp "$BATS_TEST_DIRNAME/../fixtures/valid/main.tf" "nested module/main.tf"
}

@test "TFLint checks nested modules outside .terraform" {
	# Given
	use_fixture
	mkdir -p .terraform/modules/example
	echo 'variable "unused" {}' >.terraform/modules/example/main.tf
	make terraform/lint

	# When
	mv .terraform/modules/example example
	run make terraform/lint

	# Then
	[[ $status != 0 && $output == *"terraform_unused_declarations"* ]]
}

@test "validation rejects an undefined local" {
	# Given
	use_fixture invalid

	# When
	run make validate

	# Then
	[[ $status != 0 && $output == *missing* ]]
}

@test "audit reports public SSH access" {
	# Given
	use_fixture insecure

	# When
	run make audit

	# Then
	[[ $status != 0 && $output == *AWS-0107* ]]
}

@test "Terraform propagates dependency installation failures" {
	# Given a new project

	# When
	run make TOFU=false depend

	# Then
	[[ $status != 0 ]]
}
