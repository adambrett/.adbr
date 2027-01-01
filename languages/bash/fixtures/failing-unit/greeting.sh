#!/usr/bin/env bash

if [[ "$0" == "${BASH_SOURCE[0]}" ]]; then
	set -o errexit -o errtrace -o nounset -o pipefail
fi

main() {
	echo "Goodbye $1"
}

if [[ "$0" == "${BASH_SOURCE[0]}" ]]; then
	main "$@"
fi
