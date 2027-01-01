#!/usr/bin/env bats

load ../test_helper.bash

@test "unselected languages have no targets" {
	# Given
	echo 'include .adbr/tests/fixtures/bar.mk' >>Makefile

	# When
	run make foo/build

	# Then
	[[ $status != 0 && $output == *foo/build* ]]
}

@test "languages pin the same version of each shared tool" {
	# Given
	local configs=(.adbr/languages/*/.config/mise/conf.d/*.toml)

	# When
	local config contents
	for config in "${configs[@]}"; do
		contents=$(mise config get --file "$config")
		if grep -Fxq '[tools]' <<<"$contents"; then
			mise config get --file "$config" tools >>pins
		fi
	done

	# Then each tool name occurs once after removing identical pins
	local conflicts
	set -o pipefail
	conflicts=$(sort -u pins | cut -d ' ' -f 1 | uniq -d)
	if [[ -n $conflicts ]]; then
		echo "Conflicting mise versions for $conflicts" >&2
		return 1
	fi
}

@test "the repository build publishes a guide for every language" {
	# Given
	mkdir website
	cp -R .adbr/website/{hugo.toml,go.mod,go.sum,content} website/
	in_place_checkout

	# When
	make hugo/depend build

	# Then
	grep -Fq 'Language guides' website/public/index.html
	grep -Fq 'https://github.com/adambrett/.adbr' website/public/index.html
	local file language
	for file in languages/*/*.mk; do
		language=$(basename "${file%/*}")
		[[ -s website/public/$language/index.html ]]
	done
}
