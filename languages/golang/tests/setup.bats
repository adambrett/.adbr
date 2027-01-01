#!/usr/bin/env bats

load ../../../tests/language

setup() {
	init_project "$BATS_TEST_TMPDIR" golang
	export GIT_ALLOW_PROTOCOL=file
	git init --quiet --initial-branch main .upstream
	cp -R .adbr/{make,templates} .upstream/
	mkdir .upstream/languages
	cp -R .adbr/languages/{shared,golang} .upstream/languages/
	git -C .upstream add --force .
	git -C .upstream -c user.name=Test -c user.email=test@example.org commit --quiet --message initial
	unlink .adbr
	git submodule --quiet add "$PWD/.upstream" .adbr
	cp -R "$BATS_TEST_DIRNAME/../fixtures/valid/." .
}

update_upstream() {
	sed -i.bak 's/ubuntu-latest/macos-latest/' .upstream/make/setup/github.mk
	git -C .upstream -c user.name=Test -c user.email=test@example.org commit --quiet --all --message update
}

@test "Go builds with a freshly installed submodule" {
	# Given a project with the adbr submodule

	# When
	make adbr/setup
	make build
	run ./bin/hello

	# Then
	[[ $status == 0 && $output == "hello world" ]]
	local sha
	sha=$(git -C .upstream rev-parse HEAD)
	grep --fixed-strings "@$sha" .github/workflows/build.yml
}

@test "Go builds against the updated submodule and workflow" {
	# Given
	make adbr/setup
	update_upstream

	# When
	make adbr/update
	make build
	run ./bin/hello

	# Then
	[[ $status == 0 && $output == "hello world" ]]
	grep --fixed-strings 'runner: macos-latest' .github/workflows/build.yml
	[[ -L .editorconfig && .editorconfig -ef .adbr/languages/shared/dot-editorconfig ]]
	[[ .config/mise/conf.d/10-adbr-golang.toml -ef .adbr/languages/golang/.config/mise/conf.d/10-adbr-golang.toml ]]
	local sha
	sha=$(git -C .upstream rev-parse HEAD)
	grep --fixed-strings "@$sha" .github/workflows/build.yml
}

@test "Repeating setup after an update regenerates the same workflow" {
	# Given
	make adbr/setup
	update_upstream

	# When
	make adbr/update
	mv .github/workflows/build.yml updated.yml
	make adbr/setup

	# Then
	cmp updated.yml .github/workflows/build.yml
}
