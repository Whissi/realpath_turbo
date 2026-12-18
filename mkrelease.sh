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
git archive --prefix="$prefix/" "$revision" -- \
    CREDITS LICENSE README.md composer.json config.m4 config.w32 package.xml realpath_turbo.c \
    realpath_turbo.h realpath_turbo_private.h tests | tar -xf - -C "$work"
git log "$revision" >"$work/$prefix/ChangeLog"

tar -cjf "$prefix.tar.bz2" --owner=0 --group=0 --format=posix --mode=a+rX \
    -C "$work" "$prefix"
du -h "$prefix.tar.bz2"
