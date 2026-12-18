#!/usr/bin/env bash
# Assemble the source and Windows artifacts downloaded from this run.
set -euo pipefail
export LC_ALL=C

input=${1:?Usage: ci/prepare-release.sh INPUT OUTPUT}
output=${2:?Usage: ci/prepare-release.sh INPUT OUTPUT}

die() {
    echo "prepare-release: $*" >&2
    exit 1
}

set -- "$input"/realpath_turbo-*.tar.bz2
[[ $# == 1 && -s $1 ]] || die "Expected one source archive in $input."
prefix=${1##*/}
prefix=${prefix%.tar.bz2}
tag=v${prefix#realpath_turbo-}
[[ $tag =~ ^v[0-9][0-9A-Za-z._-]*$ ]] || die "Invalid version in $prefix."
[[ -s $input/$prefix.md ]] || die "Missing release notes for $tag."
[[ -s $input/$prefix.tgz ]] || die "Missing PECL package for $tag."

# Only take top-level ZIPs. The builder also includes logs with identical names.
files=("$input/$prefix.tar.bz2" "$input/$prefix.tgz")
for php in 7.4 8.{0..6}; do
    case $php in
        7.4) compiler=vc15 ;;
        8.[0-3]) compiler=vs16 ;;
        8.[45]) compiler=vs17 ;;
        8.6) compiler=vs18 ;;
    esac
    for mode in nts ts; do
        name="php_realpath_turbo-$tag-$php-$mode-$compiler-x86_64"
        zip="$input/$name.zip"
        [[ -s $zip ]] || die "Missing $name.zip."
        unzip -tq "$zip" >/dev/null || die "Corrupt $name.zip."
        unzip -Z1 "$zip" | grep -Fx "$name.dll" >/dev/null ||
            die "Missing $name.dll in $name.zip."
        files+=("$zip")
    done
done

# Start with an empty directory so stale assets cannot enter a draft.
mkdir "$output"
mkdir "$output/assets"
cp "$input/$prefix.md" "$output/notes.md"
cp "${files[@]}" "$output/assets/"
(
    cd "$output/assets"
    sha256sum -- * > SHA256SUMS
    sha256sum --check SHA256SUMS
)
