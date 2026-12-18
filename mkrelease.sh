#!/usr/bin/env bash
set -euo pipefail

readonly REPOSITORY_URL="https://github.com/Whissi/realpath_turbo"

if (( $# > 1 )); then
    echo "Usage: $0 [VERSION]" >&2
    exit 64
fi

if [[ $(git rev-parse --is-shallow-repository) == true ]]; then
    echo "A complete ChangeLog requires full history. Run git fetch --unshallow." >&2
    exit 1
fi

revision=$(git rev-parse HEAD)
version=$(git show "$revision:realpath_turbo.h" |
    sed -n 's/^#define REALPATH_TURBO_VERSION "\([^"]*\)"$/\1/p')
if [[ ! $version =~ ^[0-9][0-9A-Za-z._-]*$ ]]; then
    echo "Invalid REALPATH_TURBO_VERSION in $revision" >&2
    exit 1
fi
if (( $# )) && [[ ${1#v} != "$version" ]]; then
    echo "Expected version $version from realpath_turbo.h, got $1" >&2
    exit 1
fi
if [[ ${GITHUB_REF_TYPE:-} == tag && $GITHUB_REF_NAME != "v$version" ]]; then
    echo "Expected release tag v$version, got $GITHUB_REF_NAME" >&2
    exit 1
fi

prefix="realpath_turbo-$version"
work=$(mktemp -d ./.realpath_turbo.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
trap 'exit 1' HUP INT QUIT ABRT TERM

# Keep the release and its changelog on the same committed revision.
export LC_ALL=C
git log --no-color --no-decorate --no-notes --no-show-signature --no-patch \
    --pretty=medium --date=default --encoding=UTF-8 "$revision" >"$work/ChangeLog"

# Start at the parent so tagging HEAD does not empty the release notes.
previous=$(git describe --tags --abbrev=0 --match 'v[0-9]*' "$revision^")
date=$(TZ=UTC git show -s --no-show-signature --date=format-local:%Y-%m-%d --format=%cd "$revision")
git log --reverse --no-merges --no-color --no-notes --no-show-signature \
    --no-patch --encoding=UTF-8 --format='%H %s' "refs/tags/$previous..$revision" >"$work/commits"
[[ -s $work/commits ]] || { echo "No commits since $previous" >&2; exit 1; }
git show "$revision:package.xml" >"$work/template.xml"
awk -v repo="$REPOSITORY_URL" -v previous="$previous" -v revision="$revision" -v version="$version" \
    -v date="$date" -v markdown="$work/notes.md" -f "$(dirname "$0")/ci/release-notes.awk" \
    "$work/commits" "$work/template.xml" >"$work/package.xml"

# Git uses the commit time for all entries, including the generated log.
git -c tar.umask=0022 -c core.autocrlf=false archive --format=tar \
    --prefix="$prefix/" --add-file="$work/ChangeLog" --add-file="$work/package.xml" "$revision" -- \
    CREDITS LICENSE README.md composer.json config.m4 config.w32 \
    realpath_turbo.c realpath_turbo.h realpath_turbo_private.h tests | \
    bzip2 -9 >"$work/$prefix.tar.bz2"
mv "$work/$prefix.tar.bz2" .
mv "$work/notes.md" "$prefix.md"
du -h "$prefix.tar.bz2"
