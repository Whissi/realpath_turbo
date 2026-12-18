#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

mode=${1:-debug}
engine=${CONTAINER_ENGINE:-podman}
revision=
case $mode in
    debug|sanitizers) ;;
    master)
        revision=$(git ls-remote --exit-code https://github.com/php/php-src.git refs/heads/master | cut -f1)
        echo "Testing php-src $revision"
        ;;
    *) echo "Usage: $0 [debug|sanitizers|master]" >&2; exit 64 ;;
esac

image="localhost/rpt-$mode"
"$engine" build --build-arg mode="$mode" --build-arg revision="$revision" -t "$image" ci/debug
tar -cf - config.m4 realpath_turbo.c realpath_turbo*.h tests/*.phpt tests/*.inc \
    tests/first tests/second tests/include?.php tests/test_realpath_turbo_effect.php |
    "$engine" run -i --rm --network=none \
        "$image" bash /run-tests.sh "$mode"
