#!/usr/bin/env bash

load "$BATS_TEST_DIRNAME/../../../tests/test_helper"

setup() {
	local dir=${BATS_TEST_DIRNAME%/tests}
	init_project "$BATS_TEST_TMPDIR" "${dir##*/}"
}

use_fixture() {
	local fixtures="$BATS_TEST_DIRNAME/../fixtures"
	cp -R "$fixtures/valid/." .
	if [[ -n ${1:-} ]]; then
		cp -R "$fixtures/$1/." .
	fi
	make adbr/setup
}

check_project() {
	make lint
	make typecheck
	make test
	make coverage
	make validate
	make audit
}
