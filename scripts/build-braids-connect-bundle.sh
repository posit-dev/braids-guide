#!/usr/bin/env bash
# Build the Braids on Connect bundles, for Linux x64 and arm64, from a posit-dev/assistant checkout.
#
# Usage: scripts/build-braids-connect-bundle.sh <assistant-checkout> <version>
# Writes release/braids-connect-<version>-linux-<arch>.tar.gz and their .sha256 files.
set -euo pipefail

if [ $# -ne 2 ]; then
  echo "Usage: $0 <assistant-checkout> <version>" >&2
  exit 1
fi

checkout=$(cd "$1" && pwd)
version=$2
pkg=$checkout/packages/connect
out=$(cd "$(dirname "$0")/.." && pwd)/release
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT

CONNECT_BUNDLE_ARCH=x64 "$pkg/scripts/build-bundle.sh" canvas

mkdir -p "$out"
for arch in x64 arm64; do
  dir=$stage/$arch
  cp -R "$pkg/deploy-braids" "$dir"
  rm -rf "$dir/rsconnect-python" "$dir/runtime"
  mkdir -p "$dir/runtime/linux-$arch"
  cp "$("$pkg/scripts/fetch-node-runtime.sh" "$arch")" "$dir/runtime/linux-$arch/node"
  chmod 0755 "$dir/runtime/linux-$arch/node"
  uv run --no-project python "$pkg/scripts/write-fastapi-manifest.py" \
    --bundle-dir "$dir" --python-version 3.12.0

  name=braids-connect-$version-linux-$arch.tar.gz
  COPYFILE_DISABLE=1 tar --no-xattrs -czf "$out/$name" -C "$dir" .
  (cd "$out" && shasum -a 256 "$name" > "$name.sha256")
  echo "Built $out/$name"
done
