#!/usr/bin/env bash
# Fetch the compiled user guide from a CodeIgniter 3 Extended release archive.
#
# Usage: scripts/fetch-user-guide.sh [version] [destination]
#   version      defaults to the version in _config.yml
#   destination  defaults to _site/user_guide
#
# Run this after `jekyll build` so the user guide is added to the built site
# (Jekyll skips Sphinx's underscore-prefixed asset directories).

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if [ "${1:-}" != "" ]; then
  VERSION="$1"
else
  VERSION="$(sed -n 's/^version:[[:space:]]*//p' _config.yml | head -n 1 | tr -d '"'"'" | xargs)"
fi

DEST="${2:-_site/user_guide}"

if [ -z "$VERSION" ]; then
  echo "Could not determine release version from _config.yml" >&2
  exit 1
fi

REPO="codeigniter3-extended/codeigniter"
ZIP_NAME="CodeIgniter-${VERSION}.zip"
URL="https://github.com/${REPO}/releases/download/${VERSION}/${ZIP_NAME}"

TMP_DIR="$(mktemp -d)"
cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

echo "Downloading ${URL}"
curl -fsSL --retry 3 -o "${TMP_DIR}/${ZIP_NAME}" "$URL"
unzip -q "${TMP_DIR}/${ZIP_NAME}" -d "${TMP_DIR}/extract"

GUIDE_DIR="$(find "${TMP_DIR}/extract" -type d -name user_guide -print -quit)"
if [ -z "$GUIDE_DIR" ] || [ ! -f "${GUIDE_DIR}/index.html" ]; then
  echo "user_guide not found in ${ZIP_NAME}" >&2
  exit 1
fi

rm -rf "$DEST"
mkdir -p "$(dirname "$DEST")"
mv "$GUIDE_DIR" "$DEST"

echo "Fetched user_guide for CodeIgniter ${VERSION} into ./${DEST}"
