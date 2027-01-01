#!/usr/bin/env bash

setup() {
	init_project "$BATS_TEST_TMPDIR"
}

init_project() {
	cd "$1" || return 1
	shift
	git init --quiet
	unset MAKEFLAGS MAKELEVEL MFLAGS HUGO_ROOT
	ln -s "${BASH_SOURCE[0]%/*}/.." .adbr
	select_languages "$@"
}

select_languages() {
	if [[ $# == 0 ]]; then
		echo 'include .adbr/make/adbr.mk' >Makefile
		return
	fi
	local language
	for language; do
		echo "include .adbr/languages/$language/$language.mk"
	done >Makefile
}

in_place_checkout() {
	cp .adbr/{Makefile,.checkmake.ini,.checkmake-includes.ini} .
	cp -R .adbr/{make,languages} .
	unlink .adbr
}

use_fixture_languages() {
	local language
	mkdir -p framework/languages
	cp -R .adbr/{make,templates} framework/
	cp -R .adbr/languages/shared framework/languages/
	for language in foo bar; do
		mkdir -p "framework/languages/$language"/{.config/mise/conf.d,fixtures,tests}
		cp ".adbr/tests/fixtures/$language.mk" "framework/languages/$language/"
		touch "framework/languages/$language"/{tests/example.bats,.config/mise/conf.d/10-adbr-"$language".toml}
	done
	unlink .adbr
	mv framework .adbr
	git init --quiet .adbr
	git -C .adbr -c user.name=Test -c user.email=test@example.org commit --quiet --allow-empty --message fixture
}
