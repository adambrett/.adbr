#!/usr/bin/env bats

load ../../../tests/language

use_release_script() {
	use_fixture
	cat >release.sh <<'SH'
#!/usr/bin/env bash
set -e
release() {
	build
	publish
}
if release; then
	echo "Released"
fi
SH
}

@test "ShellCheck detects suppressed errexit" {
	# Given
	use_release_script

	# When
	run shellcheck release.sh

	# Then
	[[ $status != 0 && $output == *SC2310* ]]
}

@test "Bash lint rejects suppressed errexit" {
	# Given
	use_release_script

	# When
	run make lint

	# Then
	[[ $status != 0 && $output == *SC2310* ]]
}

@test "Bash lint checks scripts with spaces and executable scripts without extensions" {
	# Given
	mkdir src
	cp .adbr/.editorconfig .
	echo 'one file.sh' >.gitignore
	printf "#!/usr/bin/env bash\necho \$1\n" >'src/one file.sh'
	cp 'src/one file.sh' src/script
	chmod +x src/script

	# When
	run make lint

	# Then
	[[ $status != 0 && $output == *SC2086* ]]
	[[ $output == *'src/script'* && $output == *'src/one file.sh'* ]]
}

@test "shfmt formats a file with spaces even when Git ignores it" {
	# Given
	mkdir src
	cp .adbr/.editorconfig .
	echo 'one file.sh' >.gitignore
	echo 'echo    hello' >'src/one file.sh'

	# When
	make fmt

	# Then
	[[ $(<'src/one file.sh') == 'echo hello' ]]
}

@test "Bash lint and formatting leave the adbr checkout untouched" {
	# Given
	unlink .adbr
	mkdir .adbr
	cp -R "$BATS_TEST_DIRNAME/../../.."/{make,languages,.editorconfig} .adbr/
	ln -s .adbr/.editorconfig .editorconfig
	echo 'echo    untouched' >.adbr/script.sh

	# When
	make bash/lint bash/fmt

	# Then
	[[ $(<.adbr/script.sh) == 'echo    untouched' ]]
}

@test "Bash skips dependencies but still formats a nested source directory called vendor" {
	# Given
	cp .adbr/.editorconfig .
	local paths=(node_modules vendor .venv .hugo_cache .terraform infrastructure/.terraform)
	mkdir -p src/vendor "${paths[@]}"
	for dir in "${paths[@]}"; do
		echo 'echo    unchanged' >"$dir/ignored.sh"
	done
	printf '#!/usr/bin/env bash\necho    hello\n' >src/vendor/source.sh

	# When
	make fmt bash/lint

	# Then
	for dir in "${paths[@]}"; do
		grep -Fxq 'echo    unchanged' "$dir/ignored.sh"
	done
	grep -Fxq 'echo hello' src/vendor/source.sh
}
