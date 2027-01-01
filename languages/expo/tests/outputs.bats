#!/usr/bin/env bats

load ../../../tests/language

@test "Expo refuses to build iOS through a linked directory" {
	# Given
	mkdir -p outside/{ios,android}
	ln -s outside build

	# When
	run make EXPO=true expo/build-ios

	# Then
	[[ $status != 0 && -d outside/ios ]]
}

@test "Expo refuses to build Android through a linked directory" {
	# Given
	mkdir -p outside/{ios,android}
	ln -s outside build

	# When
	run make EXPO=true GRADLE=true expo/build-android

	# Then
	[[ $status != 0 && -d outside/android && $output == *"linked build"* ]]
}

@test "Expo clean-all does not follow native project links" {
	# Given
	mkdir -p outside/{build,app/build,.gradle}
	ln -s outside ios
	ln -s outside android

	# When
	make expo/clean-all

	# Then
	[[ -d outside/build && -d outside/app/build && -d outside/.gradle ]]
}

@test "Expo clean does not follow Android app links" {
	# Given
	mkdir -p outside/build android/build
	ln -s ../outside android/app

	# When
	make expo/clean

	# Then
	[[ -d outside/build && ! -d android/build ]]
}

@test "Expo clean keeps dependencies and caches" {
	# Given
	mkdir -p build/{ios,android} coverage android/{build,app/build,.gradle} ios/build .expo node_modules

	# When
	make clean

	# Then
	[[ ! -e build && ! -e coverage && ! -e android/build && ! -e android/app/build && ! -e ios/build ]]
	[[ -d .expo && -d android/.gradle && -d node_modules ]]
}

@test "Expo clean-all removes native outputs, dependencies and caches" {
	# Given
	mkdir -p build/{ios,android} coverage android/{build,app/build,.gradle} ios/build .expo node_modules

	# When
	make -j4 clean-all

	# Then
	[[ ! -e build && ! -e coverage && ! -e ios/build && ! -e android/build && ! -e android/app/build ]]
	[[ ! -e .expo && ! -e android/.gradle && ! -e node_modules ]]
}
