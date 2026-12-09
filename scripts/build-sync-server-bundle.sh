#!/usr/bin/env bash
# Build the Braids sync server bundle for Posit Connect from a posit-dev/assistant checkout.
#
# Usage: scripts/build-sync-server-bundle.sh <assistant-checkout> <version>
# Writes release/braids-sync-server-<version>.tar.gz and its .sha256.
set -euo pipefail

if [ $# -ne 2 ]; then
  echo "Usage: $0 <assistant-checkout> <version>" >&2
  exit 1
fi

checkout=$(cd "$1" && pwd)
version=$2
out=$(cd "$(dirname "$0")/.." && pwd)/release
name=braids-sync-server-$version.tar.gz
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT

make -C "$checkout/packages/sync-server" sync bundle-connect
cp -R "$checkout/packages/sync-server/deploy-connect/." "$stage/"
find "$stage" -name __pycache__ -prune -exec rm -rf {} +
rm -rf "$stage/rsconnect-python"

uvx --from rsconnect-python rsconnect write-manifest fastapi --entrypoint app:app "$stage"

# The sync server runs on Python 3.11 or later; Connect picks any installed version that fits.
python3 - "$stage/manifest.json" <<'EOF'
import json, sys
path = sys.argv[1]
manifest = json.load(open(path))
manifest["python"]["version"] = "3.11.11"
manifest.setdefault("environment", {}).setdefault("python", {})["requires"] = ">=3.11"
with open(path, "w") as file:
    json.dump(manifest, file, indent=2)
    file.write("\n")
EOF

mkdir -p "$out"
COPYFILE_DISABLE=1 tar --no-xattrs -czf "$out/$name" -C "$stage" .
(cd "$out" && shasum -a 256 "$name" > "$name.sha256")
echo "Built $out/$name"
