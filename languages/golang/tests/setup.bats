#!/usr/bin/env bats

load ../../../tests/language

setup() {
	init_project "$BATS_TEST_TMPDIR" golang
	export GIT_ALLOW_PROTOCOL=file
	git init --quiet --initial-branch main .upstream
	cp -R .adbr/{make,templates,.github} .upstream/
	mkdir .upstream/languages
	cp -R .adbr/languages/{shared,golang} .upstream/languages/
	git -C .upstream add --force .
	git -C .upstream -c user.name=Test -c user.email=test@example.org commit --quiet --message initial
	unlink .adbr
	git submodule --quiet add "$PWD/.upstream" .adbr
	cp -R "$BATS_TEST_DIRNAME/../fixtures/valid/." .
}

assert_latest_build() {
	local actual expected
	actual=$(git -C .adbr rev-parse HEAD)
	expected=$(git -C .upstream rev-parse HEAD)
	[[ $actual == "$expected" ]]
	grep --fixed-strings 'uses: ./.adbr/.github/actions/build' .github/workflows/build.yml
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
	assert_latest_build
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
	grep --fixed-strings 'runs-on: macos-latest' .github/workflows/build.yml
	[[ -L .editorconfig && .editorconfig -ef .adbr/languages/shared/dot-editorconfig ]]
	[[ .config/mise/conf.d/10-adbr-golang.toml -ef .adbr/languages/golang/.config/mise/conf.d/10-adbr-golang.toml ]]
	assert_latest_build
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

@test "updating the build action leaves the consumer workflow unchanged" {
	# Given a project that committed the original setup
	make adbr/setup
	git add . ':!.upstream'
	git -c user.name=Test -c user.email=test@example.org commit --quiet --message setup
	sed -i.bak 's/name: Lint/name: Updated lint/' .upstream/.github/actions/build/action.yml
	git -C .upstream -c user.name=Test -c user.email=test@example.org commit --quiet --all --message update

	# When
	make adbr/update
	git diff --exit-code -- .github/workflows/build.yml
	git -c user.name=Test -c user.email=test@example.org commit --quiet --message update -- .adbr
	git clone --quiet --recurse-submodules . consumer
	cd consumer

	# Then
	grep --fixed-strings 'name: Updated lint' .adbr/.github/actions/build/action.yml
	make build
	run ./bin/hello
	[[ $status == 0 && $output == "hello world" ]]
}
