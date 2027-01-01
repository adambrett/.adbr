#!/usr/bin/env bats

load ../../../tests/language

setup() {
	init_project "$BATS_TEST_TMPDIR" hugo
	use_fixture
}

@test "Hugo lint reports warnings from the nested site without publishing" {
	# Given
	mkdir -p themed/layouts/partials
	echo '{{ .Title }}' >themed/layouts/partials/unused.html

	# When
	run make HUGO_ROOT=themed hugo/lint

	# Then
	[[ $status != 0 && $output == *unused.html*unused* && ! -e themed/public ]]
}

@test "A theme can skip unused templates while keeping other warnings fatal" {
	# Given
	echo 'HUGO_ROOT := module/example' >>Makefile
	echo '{{ .Title }}' >module/layouts/page.html
	run make hugo/lint
	[[ $status != 0 && $output == *page.html*unused* ]]

	# When
	echo 'HUGO_CHECK_UNUSED_TEMPLATES := false' >>Makefile
	make hugo/lint

	# Then
	echo '{{ warnf "theme warning" }}' >>module/layouts/home.html
	run make hugo/lint
	[[ $status != 0 && $output == *"theme warning"* && ! -e module/example/public ]]
}

@test "Hugo formats the theme layouts and leaves the nested demo alone" {
	# Given
	touch theme.toml
	echo 'HUGO_ROOT := module/example' >>Makefile
	mkdir -p module/example/layouts
	local demo=module/example/layouts/home.html
	echo '<p>{{  .Title  }}</p>' >"$demo"
	echo '<h1>{{  .Title  }}</h1>' >layouts/theme.html

	# When
	run make lint

	# Then
	[[ $status != 0 && $output == *layouts/theme.html* && $output != *module/example/layouts/home.html* ]]
	[[ $output == *'Run make hugo/fmt'* ]]
	[[ $(<"$demo") == '<p>{{  .Title  }}</p>' ]]
	[[ $(<layouts/theme.html) == '<h1>{{  .Title  }}</h1>' ]]
	make fmt
	[[ $(<"$demo") == '<p>{{  .Title  }}</p>' ]]
	[[ $(<layouts/theme.html) == '<h1>{{ .Title }}</h1>' ]]
	make lint
}

@test "Hugo formats the selected site's layouts in a nested project" {
	# Given
	mkdir -p themed/layouts
	echo '<p>{{  .Title  }}</p>' >themed/layouts/home.html
	cp themed/layouts/home.html layouts/home.html

	# When
	make HUGO_ROOT=themed hugo/fmt

	# Then
	[[ $(<themed/layouts/home.html) == '<p>{{ .Title }}</p>' ]]
	[[ $(<layouts/home.html) == '<p>{{  .Title  }}</p>' ]]
}

@test "Hugo checks the theme's CSS when the demo is a nested site" {
	# Given
	touch theme.toml
	mkdir -p assets/css
	echo '.hub { colr: red; }' >'assets/css/project hub.css'

	# When
	run make HUGO_ROOT=module/example hugo/lint

	# Then
	[[ $status != 0 && $output == *"project hub.css"*colr* ]]
}

@test "Hugo formats and sorts theme CSS and demo SCSS without touching other files" {
	# Given
	local demo='demo [site]'
	mv themed "$demo"
	echo "HUGO_ROOT := $demo" >>Makefile
	touch theme.toml
	mkdir -p assets/css "$demo"/{assets,public,static}
	local css='assets/css/project hub.css' scss="$demo/assets/site.scss"
	echo '.hub{color:red;position:relative}' >"$css"
	echo "\$ink:red;.demo{color:\$ink;display:flex}" >"$scss"
	cp "$css" "$demo/public/site.css"
	cp "$css" "$demo/static/site.css"
	printf '.hub\n  color: red\n' >assets/site.sass

	# When
	make fmt

	# Then
	[[ $(<"$css") == *$'.hub {\n'*'position: relative;'*'color: red;'* ]]
	[[ $(<"$scss") == *'display: flex;'*"color: \$ink;"* ]]
	[[ $(<"$demo/public/site.css") == '.hub{color:red;position:relative}' ]]
	[[ $(<"$demo/static/site.css") == '.hub{color:red;position:relative}' ]]
	[[ $(<assets/site.sass) == $'.hub\n  color: red' ]]
	make hugo/lint
}

@test "Hugo renders local themes and module examples in their own directories" {
	# Given
	local site
	for site in themed module/example; do
		# When
		make HUGO_ROOT="$site" build

		# Then
		grep -F "https://example.org/$site/" "$site/public/index.html"
	done
}

@test "Hugo skips a parent Go application's module" {
	# Given
	echo 'module example.org/service' >go.mod
	echo 'HUGO_ROOT := themed' >>Makefile

	# When
	run make HUGO=false depend upgrade

	# Then
	[[ $status == 0 ]]
}

@test "Hugo resolves the site's own module" {
	# Given
	echo 'HUGO_ROOT := module/example' >>Makefile

	# When
	run make depend

	# Then
	[[ $status == 0 && $output == *example.org/theme/example* ]]
}

@test "Hugo cleans the nested site and the project cache" {
	# Given
	echo 'HUGO_ROOT := themed' >>Makefile
	make build
	mkdir -p public resources/_gen themed/resources/_gen .hugo_cache
	touch .hugo_build.lock themed/.hugo_build.lock

	# When
	make clean-all

	# Then
	[[ ! -e themed/public && ! -e themed/resources/_gen && ! -e themed/.hugo_build.lock ]]
	[[ ! -e .hugo_cache && -d public && -d resources/_gen && -f .hugo_build.lock ]]
}

@test "Hugo refuses to clean a site outside the project" {
	# Given
	local other="$BATS_FILE_TMPDIR/other"
	mkdir -p "$other/public"
	ln -s "$other" website

	# When
	run make HUGO_ROOT=website clean-all

	# Then
	[[ $status != 0 && -d "$other/public" ]]
}
