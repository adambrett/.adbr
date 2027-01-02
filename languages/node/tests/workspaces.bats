#!/usr/bin/env bats

load ../../../tests/language

@test "Node installs a locked pnpm workspace and runs its root scripts with pnpm" {
	# Given
	mkdir lib
	echo '{"name":"lib","version":"1.0.0"}' >lib/package.json
	echo 'packages: [lib]' >pnpm-workspace.yaml
	echo '{"dependencies":{"lib":"workspace:*"},"scripts":{"test:unit":"printenv npm_config_user_agent"}}' >package.json
	pnpm install --offline --lockfile-only

	# When
	make depend
	run make test

	# Then
	[[ -L node_modules/lib && ! -e package-lock.json ]]
	[[ $status == 0 && $output == *"pnpm/"* ]]
}

@test "Node refuses a stale pnpm lockfile without rewriting it" {
	# Given
	echo '{}' >package.json
	pnpm install --offline --lockfile-only
	cp pnpm-lock.yaml original
	mkdir lib
	echo '{"name":"lib","version":"1.0.0"}' >lib/package.json
	echo '{"dependencies":{"lib":"file:lib"}}' >package.json

	# When
	run make depend

	# Then
	[[ $status != 0 && $output == *"frozen-lockfile"* ]]
	cmp original pnpm-lock.yaml
}

@test "Node refuses ambiguous lockfiles before installing" {
	# Given
	echo '{}' >package.json
	touch pnpm-lock.yaml
	local lock
	for lock in package-lock.json npm-shrinkwrap.json; do
		touch "$lock"

		# When
		run make depend

		# Then
		[[ $status != 0 && $output == *"pnpm-lock.yaml"* && $output == *"$lock"* ]]
		unlink "$lock"
	done
}

@test "Node accepts an explicit pnpm choice without a lockfile" {
	# Given
	echo '{}' >package.json

	# When
	make NPM=pnpm depend

	# Then
	[[ -s pnpm-lock.yaml && ! -e package-lock.json ]]
}

@test "Node refuses npm when a pnpm lockfile is present" {
	# Given
	echo '{}' >package.json
	pnpm install --offline --lockfile-only

	# When
	run make NPM=npm depend

	# Then
	[[ $status != 0 && $output == *pnpm-lock.yaml* && ! -e package-lock.json ]]
}

@test "Node runs the project typecheck script without a root tsconfig" {
	# Given
	echo '{"scripts":{"typecheck":"touch checked"}}' >package.json

	# When
	make typecheck

	# Then
	[[ -f checked ]]
}

@test "Node propagates a typecheck script failure instead of falling back to tsc" {
	# Given
	echo '{"scripts":{"typecheck":"touch checked && exit 1"}}' >package.json
	echo '{}' >tsconfig.json

	# When
	run make TSC=true node/typecheck

	# Then
	[[ $status != 0 && -f checked ]]
}

@test "Node ignores generated files at any depth but still checks source" {
	# Given
	touch .gitignore
	echo 'invalid: [' >pnpm-lock.yaml
	local dir
	for dir in node_modules apps/site/dist lib/a/b/coverage lib/a/node_modules .pnpm-store; do
		mkdir -p "$dir"
		echo 'invalid: [' >"$dir/file.yaml"
		echo '#invalid' >"$dir/file.md"
		echo receive | sed 's/ei/ie/' >"$dir/file.txt"
	done

	# When
	make lint-yaml lint-spelling lint-markdown
	echo 'invalid: [' >lib/a/source.yaml
	run make lint-yaml

	# Then
	[[ $status != 0 && $output == *source.yaml* ]]
}
