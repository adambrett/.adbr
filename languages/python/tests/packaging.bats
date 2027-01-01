#!/usr/bin/env bats

load ../../../tests/language

@test "Python rebuilds only the current wheel and source distribution" {
	# Given
	use_fixture
	make build
	test -s dist/sample-1.0.0-py3-none-any.whl
	test -s dist/sample-1.0.0.tar.gz

	sed -i.bak 's/version = "1.0.0"/version = "1.0.1"/' pyproject.toml

	# When
	make build

	# Then
	test -s dist/sample-1.0.1-py3-none-any.whl
	test -s dist/sample-1.0.1.tar.gz
	[[ ! -e dist/sample-1.0.0.tar.gz ]]
	[[ ! -e dist/sample-1.0.0-py3-none-any.whl ]]
}

@test "Python builds packaged projects with whitespace in TOML table names" {
	# Given
	use_fixture
	sed -i.bak 's/\[build-system\]/[ build-system ]/' pyproject.toml

	# When
	make build

	# Then
	test -s dist/*.whl
}

@test "Python skips unpackaged projects" {
	# Given
	use_fixture unpackaged

	# When
	make build

	# Then
	[[ ! -e dist ]]
}

@test "Python rejects stale dependencies during installation and audit" {
	# Given
	use_fixture
	echo 'invalid' >uv.lock
	for target in depend audit; do
		# When
		run make "$target"

		# Then
		[[ $status != 0 && $output == *uv.lock* ]]
	done
}

@test "Python upgrade refreshes the lockfile after removing dependencies" {
	# Given
	use_fixture unpackaged
	export UV_OFFLINE=true

	# When
	make upgrade

	# Then
	uv lock --check
}

@test "Python build reports malformed project metadata" {
	# Given
	echo '[invalid' >pyproject.toml

	# When
	run make build

	# Then
	[[ $status != 0 ]]
}

@test "Python clean removes distributions and coverage and preserves the environment" {
	# Given
	mkdir dist htmlcov .venv .pytest_cache
	touch .coverage .env uv.lock

	# When
	make clean

	# Then
	[[ ! -e dist && ! -e htmlcov && ! -e .coverage ]]
	[[ -d .venv && -d .pytest_cache && -f .env && -f uv.lock ]]
}

@test "Python clean-all removes local caches without following links or cleaning unrelated projects" {
	# Given
	mkdir -p dist htmlcov .venv .ruff_cache .pytest_cache __pycache__ src/sample/__pycache__ tests/unit/__pycache__
	mkdir -p other/{dist,.venv,__pycache__}
	ln -s ../other src/linked
	touch .coverage .env .python-version pyproject.toml uv.lock other/__pycache__/keep

	# When
	make clean-all

	# Then
	[[ ! -e dist && ! -e htmlcov && ! -e .coverage ]]
	[[ ! -e .venv && ! -e .ruff_cache && ! -e .pytest_cache ]]
	[[ ! -e __pycache__ && ! -e src/sample/__pycache__ && ! -e tests/unit/__pycache__ ]]
	[[ -f .env && -f .python-version && -f pyproject.toml && -f uv.lock ]]
	[[ -d other/dist && -d other/.venv && -f other/__pycache__/keep ]]
}
