#!/usr/bin/env bash
set -euo pipefail

# Optionally retain the exact archives and notes tested by this job.
output=${1:-}
if [[ -n $output ]]; then
    mkdir -p "$output"
    output=$(cd "$output" && pwd)
fi

cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

curl -fsSL --retry 3 https://github.com/php/pie/releases/download/1.6.4/pie.phar \
    -o "$work/pie.phar"
echo "16e87b4e3870dc3045690afaf0b6833dab4af23b418cebd121aedb96ffe1946d  $work/pie.phar" |
    sha256sum --check

# Exercise the release archive, including its file list, in a disposable PHP installation.
repo=$(git rev-parse --absolute-git-dir)
release_script="$PWD/mkrelease.sh"
mkdir "$work/rebuild" "$work/pecl"
(cd "$work" && GIT_DIR="$repo" "$release_script")
(
    cd "$work/rebuild"
    umask 077
    TZ=Pacific/Auckland GIT_DIR="$repo" "$release_script"
)
set -- "$work"/realpath_turbo-*.tar.bz2
archive=${1##*/}
cmp "$work/$archive" "$work/rebuild/$archive"
notes=${archive%.tar.bz2}.md
cmp "$work/$notes" "$work/rebuild/$notes"

# Expand the package filename inside the container.
# shellcheck disable=SC2016
"${CONTAINER_ENGINE:-podman}" run --rm --network=none -v "$work:/packages:ro" \
    -v "$work/pecl:/pecl" docker.io/library/php:8.4-cli sh -ec '
        mkdir /work
        cd /work
        tar -xjf /packages/realpath_turbo-*.tar.bz2 --strip-components=1
        pear package-validate package.xml
        pecl package package.xml
        cp "$(basename /packages/realpath_turbo-*.tar.bz2 .tar.bz2).tgz" /pecl/
        php /packages/pie.phar install -n
        php --ri realpath_turbo
    '

if [[ -n $output ]]; then
    cp "$work/$archive" "$work/$notes" "$work/pecl/${archive%.tar.bz2}.tgz" "$output/"
fi
