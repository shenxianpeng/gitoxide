#!/usr/bin/env bash
# Stamp a release version into Cargo.toml (and the matching Cargo.lock entry)
# before building, so the published wheels / sdist carry the version of the
# release tag. maturin reads the Python package version from Cargo.toml.
#
# Usage: set-version.sh 1.2.3   (a leading "v" is stripped)
# Uses perl because it is on every GitHub runner (Linux, macOS, Git Bash).
set -euo pipefail

VERSION="${1#v}"
if ! [[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+([.+-][0-9A-Za-z.+-]+)?$ ]]; then
  echo "error: '$1' is not a version" >&2
  exit 1
fi
export VERSION

# The first `version = ...` line is the one in [package].
perl -0pi -e 's/^version = "[^"]*"/version = "$ENV{VERSION}"/m' Cargo.toml
perl -0pi -e 's/(name = "gitoxide-python"\nversion = )"[^"]*"/$1"$ENV{VERSION}"/' Cargo.lock

grep -q "^version = \"$VERSION\"" Cargo.toml
grep -A1 '^name = "gitoxide-python"$' Cargo.lock | grep -q "^version = \"$VERSION\""
echo "Building version $VERSION"
