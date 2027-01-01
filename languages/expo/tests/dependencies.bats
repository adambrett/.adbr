#!/usr/bin/env bats

load ../../../tests/language

prepare_stale_lock() {
	export npm_config_offline=true
	mkdir local
	echo '{"name":"local","version":"1.0.0"}' >local/package.json
	echo '{"name":"sample","version":"1.0.0"}' >package.json
	make EXPO=true EXPO_DOCTOR=true depend
	echo '{"dependencies":{"local":"file:local"}}' >package.json
}

@test "Expo audit requires a lockfile" {
	# Given
	echo '{}' >package.json

	# When
	run make audit

	# Then
	[[ $status != 0 && $output == *"lockfile"* ]]
}

@test "Expo creates a missing lockfile" {
	# Given
	export npm_config_offline=true
	echo '{"name":"sample","version":"1.0.0"}' >package.json

	# When
	make EXPO=true EXPO_DOCTOR=true depend

	# Then
	[[ -s package-lock.json ]]
}

@test "Expo rejects a stale package-lock.json" {
	# Given
	prepare_stale_lock

	# When
	run make EXPO=true EXPO_DOCTOR=true depend

	# Then
	[[ $status != 0 && ! -e node_modules/local ]]
}

@test "Expo rejects a stale npm-shrinkwrap.json" {
	# Given
	prepare_stale_lock
	mv package-lock.json npm-shrinkwrap.json

	# When
	run make EXPO=true EXPO_DOCTOR=true depend

	# Then
	[[ $status != 0 && ! -e node_modules/local ]]
}

@test "adding Expo selects macOS and installs npm settings alongside Bash" {
	# Given
	select_languages bash
	make adbr/setup

	# When
	select_languages bash expo
	make adbr/setup

	# Then
	grep --quiet 'runs-on: macos-latest' .github/workflows/build.yml
	[[ -f .config/mise/conf.d/10-adbr-bash.toml ]]
	grep -q NPM_CONFIG_FUND .config/mise/conf.d/10-adbr-expo.toml
}

@test "Expo preserves a macOS runner selected before the language include" {
	# Given
	echo 'ADBR_BUILD_RUNNER := macos-15' >Makefile
	echo 'include .adbr/languages/expo/expo.mk' >>Makefile

	# When
	make adbr/setup

	# Then
	grep -q 'runs-on: macos-15' .github/workflows/build.yml
}
