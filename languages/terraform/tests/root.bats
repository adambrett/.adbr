#!/usr/bin/env bats

load ../../../tests/language

setup() {
	init_project "$BATS_TEST_TMPDIR" terraform
	echo 'TF_ROOT := infrastructure' >>Makefile
	mkdir infrastructure
	cp -R "$BATS_TEST_DIRNAME/../fixtures/valid/." infrastructure/
}

@test "Terraform validates the selected root even when the project root has no configuration" {
	# Given
	cp "$BATS_TEST_DIRNAME/../fixtures/invalid/invalid.tf" infrastructure/

	# When
	run make validate

	# Then
	[[ $status != 0 && $output == *missing* ]]
}

@test "Terraform rejects an empty root even when a subdirectory has configuration" {
	# Given
	echo 'TF_ROOT := .' >>Makefile

	# When
	run make validate

	# Then
	[[ $status != 0 && $output == *"No Terraform configuration"* ]]
}

@test "Terraform validates a root containing only OpenTofu configuration" {
	# Given
	mkdir module
	cp infrastructure/main.tf module/main.tofu

	# When
	run make TF_ROOT=module validate

	# Then
	[[ $status == 0 ]]
}

@test "Terraform upgrades modules in the selected root" {
	# Given
	mkdir infrastructure/example
	touch infrastructure/example/main.tf
	echo 'module "example" { source = "./example" }' >infrastructure/module.tf

	# When
	make upgrade

	# Then
	tofu -chdir=infrastructure validate
}

@test "Terraform plans changes from the selected root" {
	# Given
	make depend

	# When
	run make terraform/plan

	# Then
	[[ $status == 0 && $output == *example* ]]
}

@test "Terraform formatting and linting leave other configurations alone" {
	# Given
	local source="$BATS_TEST_DIRNAME/../fixtures/unformatted/main.tf"
	cp "$source" .
	echo 'variable "unused" {}' >unused.tf
	cp "$source" infrastructure/

	# When
	make fmt terraform/lint

	# Then
	cmp "$source" main.tf
	cmp "$BATS_TEST_DIRNAME/../fixtures/valid/main.tf" infrastructure/main.tf
}

@test "Terraform audits only the selected root" {
	# Given
	cp "$BATS_TEST_DIRNAME/../fixtures/insecure/insecure.tf" .

	# When
	run make audit

	# Then
	[[ $status == 0 ]]
}

@test "Shared lint skips downloaded modules in a checkout with spaces" {
	# Given
	mkdir "my project"
	init_project "$PWD/my project" terraform
	echo 'TF_ROOT := ./infrastructure/' >>Makefile
	make adbr/setup
	mkdir -p infrastructure/.terraform/modules/example
	printf '# Title\n# Title\n' >infrastructure/.terraform/modules/example/README.md

	# When
	run make lint-markdown

	# Then
	[[ $status == 0 ]]
}

@test "Terraform cleans only the selected root and keeps its state and lockfile" {
	# Given
	mkdir .terraform infrastructure/.terraform
	touch tfplan infrastructure/{tfplan,prod.tfplan.json,terraform.tfstate,.terraform.lock.hcl}

	# When
	make clean-all

	# Then
	[[ ! -e infrastructure/.terraform && ! -e infrastructure/tfplan && ! -e infrastructure/prod.tfplan.json ]]
	[[ -f infrastructure/terraform.tfstate && -f infrastructure/.terraform.lock.hcl ]]
	[[ -d .terraform && -f tfplan ]]
}

@test "Terraform refuses to clean outside the project" {
	# Given
	local other="$BATS_FILE_TMPDIR/other"
	mkdir -p "$other/.terraform"
	ln -s "$other" external

	# When
	run make TF_ROOT=external clean-all

	# Then
	[[ $status != 0 && -d "$other/.terraform" ]]
}

@test "Secret scanning rejects ambiguous Terraform cache paths" {
	# Given
	local roots=('infra*' 'prod,dev' 'infra prod' infrastructure/. ././infrastructure infrastructure//)
	local root
	for root in "${roots[@]}"; do
		mkdir -p "$root"

		# When
		run make TF_ROOT="$root" lint-secrets

		# Then
		[[ $status != 0 && $output == *TF_ROOT* ]]
	done
}

@test "A malformed Terraform root leaves help available" {
	# Given
	echo 'TF_ROOT := infra prod' >>Makefile

	# When
	run make help

	# Then
	[[ $status == 0 && $output == *terraform/validate* ]]
}
