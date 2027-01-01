#!/usr/bin/env bats

load ../../../test_helper.bash

@test "setup links shared settings without selecting a language" {
	# Given
	use_fixture_languages

	# When
	make adbr/setup

	# Then
	local dir=.config/mise/conf.d
	[[ .editorconfig -ef .adbr/languages/shared/dot-editorconfig ]]
	[[ -L "$dir/00-adbr.toml" && "$dir/00-adbr.toml" -ef ".adbr/languages/shared/$dir/00-adbr.toml" ]]
	[[ ! -e "$dir/10-adbr-foo.toml" && ! -L "$dir" ]]
}

@test "repeated setup keeps the existing EditorConfig link" {
	# Given
	make adbr/setup
	local original
	original=$(readlink .editorconfig)

	# When
	make adbr/setup

	# Then
	run readlink .editorconfig
	[[ $status == 0 && $output == "$original" ]]
}

@test "setup preserves local mise overrides" {
	# Given
	echo '[tools]' >mise.toml

	# When
	make adbr/setup

	# Then
	[[ $(<mise.toml) == '[tools]' ]]
}

@test "removing a language deletes only its managed links" {
	# Given
	use_fixture_languages
	touch .adbr/languages/foo/dot-foorc .adbr/languages/bar/dot-barrc
	select_languages foo
	make adbr/setup
	[[ -L .foorc && ! -L .barrc ]]
	local dir=.config/mise/conf.d
	[[ -L "$dir/10-adbr-foo.toml" ]]
	local target
	target=$(readlink "$dir/10-adbr-foo.toml")
	ln -s "$target" "$dir/mine.toml"
	ln -s missing "$dir/10-adbr-user.toml"
	ln -s mine.toml "$dir/10-adbr-bar.toml"

	# When
	select_languages
	make adbr/setup

	# Then
	[[ ! -L .foorc && ! -L .barrc ]]
	[[ ! -L "$dir/10-adbr-foo.toml" && -f "$dir/00-adbr.toml" ]]
	[[ -L "$dir/mine.toml" && -L "$dir/10-adbr-user.toml" && -L "$dir/10-adbr-bar.toml" ]]
}

@test "a local linter config stops setup before installing other links" {
	# Given
	use_fixture_languages
	touch .adbr/languages/foo/dot-foo.yaml
	select_languages foo
	echo local >.foo.yaml

	# When
	run make adbr/setup

	# Then
	[[ $status != 0 && $(<.foo.yaml) == local && ! -L .editorconfig ]]
}

@test "setup rejects a dangling link even when it points at the matching package and filename" {
	# Given
	use_fixture_languages
	touch .adbr/languages/foo/dot-foorc
	select_languages foo
	ln -s .adbr/languages/foo/.foorc .foorc

	# When
	run make adbr/setup

	# Then
	[[ $status != 0 && ! -L .editorconfig ]]
	run readlink .foorc
	[[ $status == 0 && $output == .adbr/languages/foo/.foorc ]]
}

@test "mise links reject symlinked parents" {
	# Given
	mkdir .config outside
	ln -s "$PWD/outside" .config/mise

	# When
	run make adbr/setup

	# Then
	[[ $status != 0 && ! -e outside/conf.d && ! -e .editorconfig ]]
}

@test "a conflicting link aborts before writing any files" {
	# Given
	use_fixture_languages
	select_languages foo
	mkdir -p .config/mise/conf.d
	ln -s missing .config/mise/conf.d/10-adbr-foo.toml

	# When
	run make --jobs=4 adbr/setup

	# Then
	[[ $status != 0 && ! -L .editorconfig && ! -L .config/mise/conf.d/00-adbr.toml ]]
	[[ ! -e .github && ! -e renovate.json ]]
	run readlink .config/mise/conf.d/10-adbr-foo.toml
	[[ $status == 0 && $output == missing ]]
}

@test "adding a language stops when a local file replaces the EditorConfig link" {
	# Given
	use_fixture_languages
	select_languages
	make adbr/setup
	unlink .editorconfig
	echo original >.editorconfig

	# When
	select_languages foo
	run make adbr/setup

	# Then
	[[ $status != 0 && $(<.editorconfig) == original && ! -e .config/mise/conf.d/10-adbr-foo.toml ]]
}

@test "link setup leaves generated configuration files absent" {
	# Given a project with no generated files

	# When
	make adbr/setup/links

	# Then
	[[ -L .editorconfig && ! -e .github && ! -e renovate.json ]]
}

@test "setup refuses a dangling link into the Stow tree" {
	# Given
	make adbr/setup
	local dir=.adbr/languages/shared
	unlink .editorconfig
	ln -s "$dir/missing" .editorconfig

	# When
	run make adbr/setup/links

	# Then
	[[ $status != 0 ]]
	run readlink .editorconfig
	[[ $status == 0 && $output == "$dir/missing" ]]
}

@test "a failed Stow run stops parallel setup before writing generated files" {
	# Given a new project

	# When
	run make --jobs=4 STOW=false adbr/setup

	# Then
	[[ $status != 0 && ! -e .github && ! -e renovate.json && ! -e .gitignore ]]
}

@test "setup links configuration without publishing backup files" {
	# Given
	mkdir -p package/languages
	cp -R .adbr/make package/
	cp -R .adbr/languages/shared package/languages/
	unlink .adbr
	mv package .adbr
	touch .adbr/languages/shared/{dot-editorconfig.bak,.config-backup}

	# When
	make adbr/setup/links

	# Then
	[[ -f .editorconfig && -f .config/mise/conf.d/00-adbr.toml ]]
	[[ ! -e .editorconfig.bak && ! -e .config-backup ]]
}
