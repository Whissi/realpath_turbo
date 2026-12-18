#!/usr/bin/env bash
set -euo pipefail

version=${1:?Usage: ci/test.sh PHP_VERSION}
cd "$(dirname "$0")/.."

# Build a clean copy without exposing the checkout or installing host packages.
# Expand PHP paths and test counts inside the container.
# shellcheck disable=SC2016
tar -cf - config.m4 realpath_turbo.c realpath_turbo*.h tests/*.phpt tests/*.inc \
    tests/first tests/second tests/include?.php tests/test_realpath_turbo_effect.php |
    "${CONTAINER_ENGINE:-podman}" run --rm -i --network=none \
        "docker.io/library/php:${version}-cli" sh -ec '
        mkdir /work
        cd /work
        tar -xf -
        php -v
        phpize
        ./configure
        make -j2 CFLAGS="-O2 -Wall -Wextra -Werror -Wno-unused-parameter"
        php -n -d extension="$PWD/modules/realpath_turbo.so" --ri realpath_turbo
        export NO_INTERACTION=1 REPORT_EXIT_STATUS=1 TEST_PHP_ARGS="-n --show-diff"
        make test >results.log 2>&1 || { cat results.log; exit 1; }
        cat results.log
        # Older test runners may exit successfully even if tests were skipped.
        set -- tests/*.phpt
        grep -Eq "^Tests passed *: +$# " results.log
    '
