#!/usr/bin/env bash
# Fetch the compiled user guide from the latest CodeIgniter 3 Extended release.
#
# Usage: scripts/fetch-user-guide.sh [version] [destination]
#   version      optional; defaults to the latest GitHub release (without leading "v")
#   destination  defaults to _site/user_guide
#
# Run this after `jekyll build` so the user guide is added to the built site
# (Jekyll skips Sphinx's underscore-prefixed asset directories).

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

REPO="codeigniter3-extended/codeigniter"
DEST="${2:-_site/user_guide}"

if [ "${1:-}" != "" ]; then
  VERSION="${1#v}"
  TAG="$VERSION"
  ZIP_URL="https://github.com/${REPO}/releases/download/${TAG}/CodeIgniter-${VERSION}.zip"
else
  API_URL="https://api.github.com/repos/${REPO}/releases/latest"
  AUTH_HEADER=()
  if [ -n "${GITHUB_TOKEN:-}" ]; then
    AUTH_HEADER=(-H "Authorization: Bearer ${GITHUB_TOKEN}")
  fi

  echo "Fetching latest release info from ${API_URL}"
  RELEASE_JSON="$(curl -fsSL --retry 3 "${AUTH_HEADER[@]}" \
    -H "Accept: application/vnd.github+json" \
    "$API_URL")"

  read -r TAG VERSION ZIP_URL < <(
    printf '%s' "$RELEASE_JSON" | REPO="$REPO" python3 -c '
import json
import os
import sys

repo = os.environ["REPO"]
release = json.load(sys.stdin)
tag = str(release.get("tag_name") or "")
version = tag[1:] if tag.startswith("v") else tag
asset = next(
    (
        a.get("browser_download_url")
        for a in release.get("assets", [])
        if str(a.get("name", "")).lower().endswith(".zip")
    ),
    "",
)
if not asset and tag and version:
    asset = f"https://github.com/{repo}/releases/download/{tag}/CodeIgniter-{version}.zip"
print(tag, version, asset, sep="\t")
'
  )

  if [ -z "$TAG" ] || [ -z "$VERSION" ] || [ -z "$ZIP_URL" ]; then
    echo "Could not determine latest release from GitHub API" >&2
    exit 1
  fi
fi

TMP_DIR="$(mktemp -d)"
cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

ZIP_NAME="CodeIgniter-${VERSION}.zip"

echo "Downloading user guide for ${VERSION} from ${ZIP_URL}"
curl -fsSL --retry 3 -o "${TMP_DIR}/${ZIP_NAME}" "$ZIP_URL"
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
