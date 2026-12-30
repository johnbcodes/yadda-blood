#!/usr/bin/env bash
# Prints the version in pkg/yadda/package.blood, and puts what its release needs into dist/:
# the package as an archive, its checksum, and the version's part of the changelog.
# CI runs this for every change, so that a version without a changelog doesn't get to main.
set -euo pipefail
cd "$(dirname "$0")/.."

die() { echo "dev/release.sh: $1" >&2; exit 1; }

version=$(sed -nE 's/^    version: "([^"]*)"$/\1/p' pkg/yadda/package.blood)
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$ ]] || die "pkg/yadda/package.blood has no version such as 1.2.3, but '$version'"
grep -qF "tag: \"v$version\"" docs/getting-started.md || die "docs/getting-started.md doesn't install v$version"

rm -rf dist
mkdir dist
# The heading is "## 1.2.3 - 2026-12-30". $(...) removes the blank lines at the end, and sed those at the start.
notes=$(awk -v version="$version" '/^## / { found = $2 == version; next } found' CHANGELOG.md | sed '/./,$!d')
[[ -n $notes ]] || die "CHANGELOG.md says nothing about $version"
printf '%s\n' "$notes" >dist/notes.md

archive=yadda-$version.tar.gz
# Blood wants the package at pkg/yadda, so the archive has that path. The license has to come with it.
git archive -o "dist/$archive" --prefix=pkg/yadda/ --add-file=LICENSE --prefix= HEAD pkg/yadda
(cd dist && sha256sum "$archive" >SHA256SUMS.txt)
echo "$version"
