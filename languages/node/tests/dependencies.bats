#!/usr/bin/env bats

load ../../../tests/language

prepare_stale_lock() {
	export npm_config_offline=true
	mkdir local
	echo '{"name":"local","version":"1.0.0"}' >local/package.json
	echo '{"name":"sample","version":"1.0.0"}' >package.json
	make depend
	echo '{"dependencies":{"local":"file:local"}}' >package.json
}

@test "audit reports a vulnerable dependency from the lockfile" {
	# Given
	use_fixture vulnerable

	# When
	run make audit

	# Then
	[[ $status != 0 && $output == *"npm audit report"*lodash* ]]
}

@test "Node creates a missing lockfile" {
	# Given
	export npm_config_offline=true
	echo '{"name":"sample","version":"1.0.0"}' >package.json

	# When
	make depend

	# Then
	[[ -s package-lock.json ]]
}

@test "Node rejects a stale package-lock.json" {
	# Given
	prepare_stale_lock

	# When
	run make depend

	# Then
	[[ $status != 0 && ! -e node_modules/local ]]
}

@test "Node rejects a stale npm-shrinkwrap.json" {
	# Given
	prepare_stale_lock
	mv package-lock.json npm-shrinkwrap.json

	# When
	run make depend

	# Then
	[[ $status != 0 && ! -e node_modules/local ]]
}

@test "Node upgrade refreshes a stale lockfile and installs the local dependency" {
	# Given
	prepare_stale_lock

	# When
	make upgrade

	# Then
	[[ -f node_modules/local/package.json ]]
	npm ci --dry-run
}

@test "Node clean removes root outputs and keeps dependencies" {
	# Given
	mkdir -p dist coverage node_modules web/{node_modules,dist,coverage}
	touch dist/bundle coverage/report node_modules/dependency

	# When
	make --jobs=4 clean

	# Then
	[[ ! -e dist && ! -e coverage && -f node_modules/dependency ]]
	[[ -d web/dist && -d web/coverage && -d web/node_modules ]]
}

@test "Node clean-all removes root dependencies and leaves nested projects alone" {
	# Given
	mkdir -p dist coverage node_modules web/{node_modules,dist,coverage}

	# When
	make clean-all

	# Then
	[[ ! -e dist && ! -e coverage && ! -e node_modules ]]
	[[ -d web/dist && -d web/coverage && -d web/node_modules ]]
}
