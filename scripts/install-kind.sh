#!/usr/bin/env bash
set -euo pipefail

VERSION="${1:-v0.24.0}"
OS="$(uname | tr '[:upper:]' '[:lower:]')"
ARCH="$(uname -m)"

case "$ARCH" in
  x86_64) ARCH="amd64" ;;
  aarch64|arm64) ARCH="arm64" ;;
  *)
    echo "Unsupported architecture: $ARCH"
    exit 1
    ;;
esac

URL="https://kind.sigs.k8s.io/dl/${VERSION}/kind-${OS}-${ARCH}"
INSTALL_DIR="${HOME}/.local/bin"
TARGET="${INSTALL_DIR}/kind"

mkdir -p "$INSTALL_DIR"
echo "Downloading ${URL}"
curl -fsSL "$URL" -o "$TARGET"
chmod +x "$TARGET"

echo
echo "Installed kind to: $TARGET"
echo "Add to PATH if needed:"
echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
echo "Verify:"
echo "  kind --version"
