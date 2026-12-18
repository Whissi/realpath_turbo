#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 1 || ! $1 =~ ^[0-9][0-9A-Za-z._-]*$ ]]; then
    echo "Usage: $0 VERSION" >&2
    exit 64
fi

if [[ $(git rev-parse --is-shallow-repository) == true ]]; then
    echo "A complete ChangeLog requires full history. Run git fetch --unshallow." >&2
    exit 1
fi

prefix="realpath_turbo-$1"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
trap 'exit 1' HUP INT QUIT ABRT TERM

# Keep the release and its changelog on the same committed revision.
revision=$(git rev-parse HEAD)
export LC_ALL=C
git log --no-color --no-decorate --no-notes --no-show-signature --no-patch \
    --pretty=medium --date=default --encoding=UTF-8 "$revision" >"$work/ChangeLog"

# Git uses the commit time for all entries, including the generated log.
git -c tar.umask=0022 -c core.autocrlf=false archive --format=tar \
    --prefix="$prefix/" --add-file="$work/ChangeLog" "$revision" -- \
    CREDITS LICENSE README.md composer.json config.m4 config.w32 package.xml \
    realpath_turbo.c realpath_turbo.h realpath_turbo_private.h tests | \
    bzip2 -9 >"$work/$prefix.tar.bz2"
mv "$work/$prefix.tar.bz2" .
du -h "$prefix.tar.bz2"
