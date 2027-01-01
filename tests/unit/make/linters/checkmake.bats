#!/usr/bin/env bats

load ../../../test_helper.bash

@test "Checkmake accepts the consumer Makefile" {
	# Given the default consumer Makefile

	# When
	run make lint-make

	# Then
	[[ $status == 0 ]]
}

@test "Checkmake rejects a consumer target missing a phony declaration" {
	# Given
	echo 'forgotten: help' >>Makefile

	# When
	run make lint-make

	# Then
	[[ $status != 0 && $output == *phonydeclared* && $output == *forgotten* ]]
}

@test "Checkmake accepts adbr Makefiles" {
	# Given
	in_place_checkout

	# When
	run make lint-make

	# Then
	[[ $status == 0 ]]
}

@test "Checkmake reports duplicate targets in linter includes" {
	# Given
	in_place_checkout
	printf 'duplicate:\n\ttrue\nduplicate:\n\ttrue\n' >>make/linters/typos.mk

	# When
	run make lint-make

	# Then
	[[ $status != 0 && $output == *uniquetargets* && $output == *make/linters/typos.mk* ]]
}

@test "Checkmake reports duplicate targets in setup includes" {
	# Given
	in_place_checkout
	printf 'duplicate:\n\ttrue\nduplicate:\n\ttrue\n' >>make/setup/setup.mk

	# When
	run make lint-make

	# Then
	[[ $status != 0 && $output == *uniquetargets* && $output == *make/setup/setup.mk* ]]
}

@test "Checkmake reports duplicate targets in unselected language includes" {
	# Given
	in_place_checkout
	mkdir languages/example
	printf 'duplicate:\n\ttrue\nduplicate:\n\ttrue\n' >>languages/example/example.mk

	# When
	run make lint-make

	# Then
	[[ $status != 0 && $output == *uniquetargets* && $output == *languages/example/example.mk* ]]
}
