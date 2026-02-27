#!/usr/bin/env bash
set -euo pipefail

# Update script for slidev-nix
# Usage: ./update.sh [version]
# If no version is provided, fetches the latest from npm
#
# This script:
# 1. Downloads the new npm package
# 2. Computes the src hash
# 3. Generates a fresh package-lock.json by running npm install
# 4. Computes the npmDepsHash
# 5. Updates default.nix

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
VERSION="${1:-}"
NPM_PACKAGE="@slidev/cli"

if [ -z "$VERSION" ]; then
  echo "Fetching latest version..."
  VERSION=$(curl -s "https://registry.npmjs.org/$NPM_PACKAGE" | jq -r '."dist-tags".latest')
  echo "Latest version: $VERSION"
fi

echo "Updating to version $VERSION..."

# Download the npm package to temp dir
TMPDIR=$(mktemp -d)
cd "$TMPDIR"
curl -sL "https://registry.npmjs.org/$NPM_PACKAGE/-/cli-$VERSION.tgz" -o package.tgz

# Compute src hash
SRC_HASH=$(nix hash file package.tgz)
echo "src hash: $SRC_HASH"

# Extract
tar -xzf package.tgz
cd package

# Generate package-lock.json by running npm install
echo "Generating package-lock.json..."
export PATH="$HOME/.nix-profile/bin:$PATH"
npm install --package-lock-only 2>/dev/null || true

if [ -f "package-lock.json" ]; then
  cp package-lock.json "$REPO_DIR/package-lock.json"
  echo "Updated package-lock.json"
else
  echo "WARNING: Could not generate package-lock.json"
fi

# Compute npm deps hash
echo "Computing npmDepsHash..."
cd "$REPO_DIR"
NPM_DEPS_HASH=$(nix run nixpkgs#prefetch-npm-deps -- "$REPO_DIR/package-lock.json" 2>/dev/null | tail -1)
echo "npmDepsHash: $NPM_DEPS_HASH"

# Cleanup
rm -rf "$TMPDIR"

# Update default.nix
sed -i "s/version = \".*\"/version = \"$VERSION\"/" "$REPO_DIR/default.nix"
sed -i "s|hash = \"sha256-[A-Za-z0-9+/=]*\"|hash = \"sha256-$SRC_HASH\"|" "$REPO_DIR/default.nix"
sed -i "s|npmDepsHash = \"sha256-[A-Za-z0-9+/=]*\"|npmDepsHash = \"sha256-$NPM_DEPS_HASH\"|" "$REPO_DIR/default.nix"

echo ""
echo "Updated default.nix to version $VERSION"
echo ""
echo "Verify the build works with:"
echo "  nix build"
