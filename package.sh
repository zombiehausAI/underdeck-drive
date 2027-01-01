#!/usr/bin/env bash
# Builds what a release carries: the plugin folder as an archive, and its checksum.
# Usage: ./package.sh [version]
set -euo pipefail
cd "$(dirname "$0")"
version="${1:-$(git describe --tags --always)}"
version="${version#v}"
rm -rf dist
mkdir dist
package="drive-$version.tar.gz"
tar -czf "dist/$package" --exclude=__pycache__ --exclude=.venv --owner=0 --group=0 drive
(cd dist && sha256sum "$package" > SHA256SUMS)
echo "Built dist/$package"
