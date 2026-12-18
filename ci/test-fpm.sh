#!/usr/bin/env bash
set -euo pipefail

version=${1:?Usage: ci/test-fpm.sh PHP_VERSION}
cd "$(dirname "$0")/.."
tar -cf - config.m4 realpath_turbo.c realpath_turbo*.h ci/fpm |
    "${CONTAINER_ENGINE:-podman}" run --rm -i --network=none \
        "docker.io/library/php:${version}-fpm" bash -ec '
        mkdir /work
        cd /work
        tar -xf -
        phpize
        ./configure
        make -j2
        # Use the FastCGI client shipped with this PHP version.
        tar -xOf /usr/src/php.tar.xz --wildcards "*/sapi/fpm/tests/fcgi.inc" >fcgi.inc
        bash ci/fpm/run.sh
    '
