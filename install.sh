#!/bin/bash
set -euo pipefail

version=${VERSION#v}
if [ -z "$version" ]; then
  if [ ! -f "$PACKAGE" ]; then
    echo "::error::no $PACKAGE to read the version of heff from: give version, or check out the repository first"
    exit 1
  fi
  version=$(tr '\n' ' ' < "$PACKAGE" | sed -n 's/.*[{,][[:space:]]*heff[[:space:]]*=[[:space:]]*"\([^"]*\)".*/\1/p')
  if [ -z "$version" ]; then
    echo "::error::$PACKAGE does not say which heff it is for"
    exit 1
  fi
fi

case "$RUNNER_OS-$RUNNER_ARCH" in
  Linux-X64) platform=linux-x64 archive=tar.gz ;;
  Linux-ARM64) platform=linux-arm64 archive=tar.gz ;;
  macOS-ARM64) platform=macos-arm64 archive=tar.gz ;;
  Windows-X64) platform=windows-x64 archive=zip ;;
  *)
    echo "::error::heff has no release for $RUNNER_OS on $RUNNER_ARCH"
    exit 1 ;;
esac

name=heff-$version-$platform
release=https://github.com/0xfe-project/heff/releases/download/v$version
cd "$RUNNER_TEMP"
rm -rf setup-heff
mkdir setup-heff
cd setup-heff
curl -fsSL --retry 3 -O "$release/SHA256SUMS" -O "$release/$name.$archive"

sum=$(awk -v file="$name.$archive" '$2 == file || $2 == "*" file { print $1 }' SHA256SUMS)
if [ -z "$sum" ]; then
  echo "::error::$name.$archive is not in SHA256SUMS"
  exit 1
fi
if command -v sha256sum > /dev/null; then
  echo "$sum  $name.$archive" | sha256sum -c -
else
  echo "$sum  $name.$archive" | shasum -a 256 -c -
fi

if [ "$archive" = zip ]; then
  "$(cygpath "$SYSTEMROOT")/System32/tar.exe" -xf "$name.$archive"
else
  tar -xzf "$name.$archive"
fi

bin=$PWD/$name/bin
if [ "$RUNNER_OS" = Windows ]; then
  bin=$(cygpath -w "$bin")
fi
echo "$bin" >> "$GITHUB_PATH"
echo "version=$version" >> "$GITHUB_OUTPUT"
