#!/usr/bin/env bash
# Builds one installation ZIP for Retail and Forever.
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
if [[ $# != 2 || $1 != --output-dir ]]; then
    echo 'Aufruf: ./tools/release.sh --output-dir VERZEICHNIS' >&2
    exit 2
fi
out=$(realpath -m -- "$2")
./tools/check.sh
version=$(awk '/^## Version:/ {print $3}' BuddyRotation.toc)
if [[ ! -s RELEASE_NOTES.md ]] ||
    [[ $(head -n 1 RELEASE_NOTES.md) != "# v$version" ]] ||
    ! grep -q '^- [^[:space:]]' RELEASE_NOTES.md; then
    printf 'RELEASE_NOTES.md must contain the v%s heading and at least one release note.\n' "$version" >&2
    exit 1
fi
mkdir -p -- "$out"
stage=$(mktemp -d -- "$out/.buddyrotation.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
mapfile -t files < <(grep -v -e '^#' -e '^$' BuddyRotation.toc | tr '\\\\' '/')
mkdir -p -- "$stage/BuddyRotation/Media"
cp -- BuddyRotation.toc "$stage/BuddyRotation/"
cp --parents -- "${files[@]}" "$stage/BuddyRotation/"
cp -- Media/Icon.tga Media/Inter-SemiBold.ttf Media/OFL-Inter.txt "$stage/BuddyRotation/Media/"
(cd "$stage" && zip -qr package.zip BuddyRotation && unzip -tq package.zip)
ln -- "$stage/package.zip" "$out/BuddyRotation-$version.zip"
