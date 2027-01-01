#!/usr/bin/env bats

load ../../../tests/language

@test "Hugo passes project checks and builds with the configured base URL" {
	# Given
	use_fixture
	make depend
	check_project

	# When
	make build

	# Then
	grep -F 'https://example.org/site/' "./public/index.html"
}

@test "Hugo removes obsolete pages on rebuild" {
	# Given
	use_fixture
	mkdir -p static
	echo original >static/old.html
	make build
	[[ -s public/old.html ]]

	mv static/old.html static/new.html

	# When
	make build

	# Then
	[[ -s public/new.html && ! -e public/old.html ]]
}

@test "Hugo honours a base URL set after the language include" {
	# Given
	use_fixture
	echo 'HUGO_BASEURL := https://example.org/docs/' >>Makefile

	# When
	make build

	# Then
	grep -F 'https://example.org/docs/' public/index.html
}

@test "Hugo lint ignores cached modules with an empty gitignore" {
	# Given
	use_fixture
	: >.gitignore
	mkdir -p .hugo_cache/modules
	printf '# Title\n# Title\n' >.hugo_cache/modules/README.md

	# When
	run make lint

	# Then
	[[ $status == 0 ]]
}

@test "Biome discovers nested SCSS and skips generated and cached styles" {
	# Given
	use_fixture
	mkdir -p themed/{assets,public/assets} .hugo_cache/module/assets
	echo '.generated { colr: red; }' >themed/public/assets/generated.css
	echo '.cached { colr: red; }' >.hugo_cache/module/assets/cached.css
	echo "\$ink: red; .projectHub { &__pageTitle { color: \$ink; } }" >themed/assets/site.scss
	make hugo/lint

	# When
	echo '.hub { colr: red; }' >>themed/assets/site.scss
	run make hugo/lint

	# Then
	[[ $status != 0 && $output == *site.scss*colr* ]]
}

@test "Hugo propagates formatter failures even when no files are listed" {
	# Given
	use_fixture

	# When
	run make GOTMPLFMT=false hugo/lint

	# Then
	[[ $status != 0 && ! -e public ]]
}

@test "Hugo checks declaration order by default without rewriting styles" {
	# Given
	use_fixture
	mkdir assets
	echo '.projectHub { position: relative; color: red; }' >assets/site.css
	make hugo/lint

	# When
	echo '.projectHub { color: red; position: relative; }' >assets/site.css
	run make hugo/lint

	# Then
	[[ $status != 0 && $output == *useSortedProperties* ]]
	grep -F 'color: red; position: relative;' assets/site.css
}

@test "Hugo formatting skips directories named like stylesheets" {
	# Given
	mkdir -p assets/other.css
	echo 'const x=1' >assets/other.css/site.js

	# When
	make hugo/fmt

	# Then
	[[ $(<assets/other.css/site.js) == 'const x=1' ]]
}

@test "Hugo formatting preserves the cascade when sorting would change a border" {
	# Given
	mkdir assets
	echo '.hub { border-left: 2px solid; border-color: red; }' >assets/site.css

	# When
	run make hugo/fmt

	# Then
	[[ $status != 0 && $output == *useSortedProperties* ]]
	[[ $(<assets/site.css) == *'border-left: 2px solid;'*'border-color: red;'* ]]
}

@test "Hugo lint rejects a broken template" {
	# Given
	use_fixture invalid

	# When
	run make lint

	# Then
	[[ $status != 0 && $output == *home.html*Missing* ]]
}

@test "Hugo lint rejects warnings without publishing" {
	# Given
	use_fixture warning

	# When
	run make lint

	# Then
	[[ $status != 0 && $output == *"intentional warning"* && ! -e public ]]
}

@test "Hugo skips module commands only when the project has no go.mod" {
	# Given
	make HUGO=false depend upgrade

	# When
	touch go.mod
	for target in depend upgrade; do
		run make HUGO=false "$target"

		# Then
		[[ $status != 0 ]]
	done
}

@test "Hugo lint preserves the published site" {
	# Given
	use_fixture
	mkdir public
	echo original >public/index.html

	# When
	make lint

	# Then
	[[ $(<public/index.html) == original ]]
}

@test "Hugo clean-all preserves linked resources" {
	# Given
	mkdir -p public .hugo_cache other/{public,.hugo_cache,_gen}
	ln -s other resources
	touch .hugo_build.lock hugo.toml other/_gen/keep

	# When
	make clean-all

	# Then
	[[ ! -e public && ! -e .hugo_cache && ! -e .hugo_build.lock ]]
	[[ -f hugo.toml && -L resources && -f other/_gen/keep ]]
	[[ -d other/public && -d other/.hugo_cache ]]
}

@test "Hugo refuses to publish through a linked public directory" {
	# Given
	mkdir elsewhere
	ln -s elsewhere public

	# When
	run make HUGO=true build

	# Then
	[[ $status != 0 ]]
}

@test "Hugo clean keeps generated resources" {
	# Given
	mkdir -p public .hugo_cache resources/_gen
	touch .hugo_build.lock

	# When
	make clean

	# Then
	[[ ! -e public && -d .hugo_cache && -d resources/_gen && -f .hugo_build.lock ]]
}

@test "Hugo clean-all removes generated resources" {
	# Given
	mkdir -p public .hugo_cache resources/_gen
	touch .hugo_build.lock

	# When
	make clean-all

	# Then
	[[ ! -e .hugo_cache && ! -e resources/_gen && ! -e .hugo_build.lock ]]
}

@test "Hugo lint rejects unused templates" {
	# Given
	use_fixture
	mkdir -p layouts/partials
	echo '{{ .Title }}' >layouts/partials/unused.html

	# When
	run make lint

	# Then
	[[ $status != 0 && $output == *unused.html*unused* ]]
}
