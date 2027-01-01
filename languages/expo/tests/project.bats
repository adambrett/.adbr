#!/usr/bin/env bats

load ../../../tests/language

setup_file() {
	mkdir "$BATS_FILE_TMPDIR/project"
	init_project "$BATS_FILE_TMPDIR/project" expo
	use_fixture
	make depend
}

setup() {
	init_project "$BATS_TEST_TMPDIR" expo
	ln -s "$BATS_FILE_TMPDIR/project/node_modules" node_modules
}

@test "Expo passes the project checks" {
	# Given a valid project

	# When
	cd "$BATS_FILE_TMPDIR/project"
	check_project

	# Then
	[[ -s coverage/lcov.info ]]
}

@test "Expo builds iOS and Android applications" {
	# Given
	cd "$BATS_FILE_TMPDIR/project"
	mkdir -p build/{ios,android}
	touch build/ios/old.app build/android/old.apk

	# When
	make build

	# Then
	[[ ! -e build/ios/old.app && ! -e build/android/old.apk ]]
	test -s ./build/ios/*.app/Info.plist
	test -s ./build/android/*.apk
}

@test "Expo lint rejects invalid source" {
	# Given
	use_fixture invalid

	# When
	run make lint

	# Then
	[[ $status != 0 && $output == *App.tsx* ]]
}

@test "Expo typecheck rejects an invalid assignment" {
	# Given
	use_fixture type-error

	# When
	run make typecheck

	# Then
	[[ $status != 0 && $output == *message.ts*TS2322* ]]
}

@test "Expo test reports a wrong greeting" {
	# Given
	use_fixture failing-unit

	# When
	run make test

	# Then
	[[ $status != 0 && $output == *Goodbye* ]]
}

@test "Expo coverage fails below 80 percent" {
	# Given
	use_fixture low-coverage

	# When
	run make coverage

	# Then
	[[ $status != 0 && $output == *threshold*"80%"* ]]
}
