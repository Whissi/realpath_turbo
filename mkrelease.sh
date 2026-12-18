#!/usr/bin/env bash
set -euo pipefail

readonly REPOSITORY_URL="https://github.com/Whissi/realpath_turbo"

usage() {
    cat <<'HELP'
Usage: ./mkrelease.sh [VERSION]
       ./mkrelease.sh -h | --help

Build a realpath_turbo source release from the current Git commit.
Uncommitted changes are excluded. Nothing is tagged or published.

  VERSION     Check the version in realpath_turbo.h against VERSION
              or vVERSION. Omit it to use the committed version.
  -h, --help  Show this help and exit.

Examples:
  ./mkrelease.sh
  ./mkrelease.sh 2.1.0

Output in the current directory (existing files are replaced):
  realpath_turbo-VERSION.tar.bz2   Source archive with full ChangeLog
  realpath_turbo-VERSION.md        Release notes since the previous tag

Run from the repository root with full history and release tags.
Requires Bash, Git with archive --add-file, awk, sed and bzip2.
HELP
}

die() {
    printf 'mkrelease.sh: %s\n' "$1" >&2
    exit "${2:-1}"
}

if (( $# > 1 )); then
    die "Too many arguments. Try ./mkrelease.sh --help." 64
fi
case ${1:-} in
    -h|--help) usage; exit 0 ;;
    -*) die "Unknown option '$1'. Try ./mkrelease.sh --help." 64 ;;
esac

for tool in git awk sed bzip2 mktemp dirname mv rm; do
    command -v "$tool" >/dev/null || die "Missing required command '$tool'. Install it and retry."
done

revision=$(git rev-parse --verify HEAD 2>/dev/null) ||
    die "Cannot read HEAD. Run this script from the realpath_turbo repository."
if [[ $(git rev-parse --is-shallow-repository) == true ]]; then
    die "A complete ChangeLog requires full history. Run git fetch --unshallow --tags."
fi

version=$(git show "$revision:realpath_turbo.h" |
    sed -n 's/^#define REALPATH_TURBO_VERSION "\([^"]*\)"$/\1/p')
if [[ ! $version =~ ^[0-9][0-9A-Za-z._-]*$ ]]; then
    die "Invalid REALPATH_TURBO_VERSION in realpath_turbo.h at $revision."
fi
if (( $# )) && [[ ${1#v} != "$version" ]]; then
    die "Expected version $version from realpath_turbo.h, got '$1'." 64
fi
if [[ ${GITHUB_REF_TYPE:-} == tag && ${GITHUB_REF_NAME:-} != "v$version" ]]; then
    die "Expected release tag v$version, got '${GITHUB_REF_NAME:-}'."
fi

# Start at the parent so tagging HEAD does not empty the release notes.
previous=$(git describe --tags --abbrev=0 --match 'v[0-9]*' "$revision^" 2>/dev/null) ||
    die "No previous release tag found. Run git fetch --tags and retry."
prefix="realpath_turbo-$version"
work=$(mktemp -d ./.realpath_turbo.XXXXXXXX) ||
    die "Cannot create a temporary directory in $PWD."
trap 'rm -rf "$work"' EXIT
trap 'exit 1' HUP INT QUIT ABRT TERM

export LC_ALL=C
printf '>>> Building realpath_turbo %s from commit %.12s\n' "$version" "$revision"
echo '>>> Creating ChangeLog from the full Git history'
git log --no-color --no-decorate --no-notes --no-show-signature --no-patch \
    --pretty=medium --date=default --encoding=UTF-8 "$revision" >"$work/ChangeLog" ||
    die "Failed to write ChangeLog."

echo ">>> Preparing GitHub and PECL release notes since $previous"
date=$(TZ=UTC git show -s --no-show-signature --date=format-local:%Y-%m-%d --format=%cd "$revision")
git log --reverse --no-merges --no-color --no-notes --no-show-signature \
    --no-patch --encoding=UTF-8 --format='%H %s' "refs/tags/$previous..$revision" >"$work/commits"
[[ -s $work/commits ]] || die "No commits since $previous."
git show "$revision:package.xml" >"$work/template.xml"
awk -v repo="$REPOSITORY_URL" -v previous="$previous" -v revision="$revision" -v version="$version" \
    -v date="$date" -v markdown="$work/notes.md" -f "$(dirname "$0")/ci/release-notes.awk" \
    "$work/commits" "$work/template.xml" >"$work/package.xml" ||
    die "Failed to generate release notes and package.xml."

echo ">>> Creating $prefix.tar.bz2"
# Git uses the commit time for all entries, including the generated files.
git -c tar.umask=0022 -c core.autocrlf=false archive --format=tar \
    --prefix="$prefix/" --add-file="$work/ChangeLog" --add-file="$work/package.xml" "$revision" -- \
    CREDITS LICENSE README.md composer.json config.m4 config.w32 \
    realpath_turbo.c realpath_turbo.h realpath_turbo_private.h tests | \
    bzip2 -9 >"$work/$prefix.tar.bz2" ||
    die "Failed to create $prefix.tar.bz2."

mv "$work/$prefix.tar.bz2" .
mv "$work/notes.md" "$prefix.md"
printf '>>> Created both files in %s\n    %s.tar.bz2\n    %s.md\n' "$PWD" "$prefix" "$prefix"
