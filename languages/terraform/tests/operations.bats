#!/usr/bin/env bats

load ../../../tests/language

@test "OpenTofu previews infrastructure changes" {
	# Given
	use_fixture
	make depend

	# When
	run env TF_VAR_project=consumer make terraform/plan

	# Then
	[[ $status == 0 && $output == *consumer* ]]
}

@test "Terraform apply requires approval by default" {
	# Given no automatic approval

	# When
	run make TOFU=echo terraform/apply

	# Then
	[[ $status == 0 && $output == apply ]]
}

@test "Terraform apply accepts explicit automatic approval" {
	# Given automatic approval enabled

	# When
	run make TF_AUTO_APPROVE=true TOFU=echo terraform/apply

	# Then
	[[ $status == 0 && $output == 'apply -auto-approve' ]]
}

@test "Terraform keeps interactive approval for malformed values containing true" {
	# Given
	export TF_AUTO_APPROVE="not true"

	# When
	run make TOFU=echo terraform/apply

	# Then
	[[ $status == 0 && $output == apply ]]
}

@test "Terraform clean-all removes root plans and providers and preserves local configuration and state" {
	# Given
	mkdir -p .terraform other/.terraform
	touch tfplan tfplan.json prod.tfplan prod.tfplan.json other/tfplan
	touch .env .terraform.lock.hcl terraform.tfstate terraform.tfstate.backup terraform.tfvars main.tf

	# When
	make clean-all

	# Then
	[[ ! -d .terraform && ! -e tfplan && ! -e tfplan.json && ! -e prod.tfplan && ! -e prod.tfplan.json ]]
	[[ -f .env && -f .terraform.lock.hcl && -f terraform.tfstate && -f terraform.tfstate.backup ]]
	[[ -f terraform.tfvars && -f main.tf && -d other/.terraform && -f other/tfplan ]]
}

@test "failed plan summaries remove temporary files and preserve saved plans" {
	# Given
	mkdir tmp
	touch tfplan tfplan.json

	# When
	run env TMPDIR="$PWD/tmp" make TOFU=echo TF_SUMMARIZE=false terraform/plan

	# Then
	local remaining
	remaining=$(ls -A tmp)
	[[ $status != 0 && $output == *'plan -out='* && -z $remaining ]]
	[[ -f tfplan && -f tfplan.json ]]
}

@test "Terraform clean keeps plans and providers" {
	# Given
	mkdir .terraform
	touch tfplan tfplan.json prod.tfplan prod.tfplan.json

	# When
	make clean

	# Then
	[[ -d .terraform && -f tfplan && -f tfplan.json && -f prod.tfplan && -f prod.tfplan.json ]]
}
