#!/usr/bin/env bats

load ../../../test_helper.bash

@test "Markdown lint skips the adbr checkout" {
	# Given
	unlink .adbr
	mkdir .adbr
	cp -R "$BATS_TEST_DIRNAME/../../../.."/{make,languages,.rumdl.toml} .adbr/
	touch .gitignore
	echo '#invalid' >.adbr/file.md

	# When
	run make lint-markdown

	# Then
	[[ $status == 0 ]]
}

@test "Markdown lint respects Git ignores" {
	# Given
	mkdir ignored
	echo ignored/ >.gitignore
	echo '#invalid' >ignored/file.md

	# When
	run make lint-markdown

	# Then
	[[ $status == 0 ]]
}

@test "Markdown lint checks visible build output" {
	# Given
	mkdir build
	touch .gitignore
	echo '#invalid' >build/file.md

	# When
	run make lint-markdown

	# Then
	[[ $status != 0 && $output == *build/file.md* ]]
}

@test "Markdown lint rejects duplicate headings at different levels in MDX" {
	# Given
	printf '# Greeting\n\n## Greeting\n' >page.mdx

	# When
	run make lint-markdown

	# Then
	[[ $status != 0 && $output == *page.mdx*MD024* ]]
}
