#!/usr/bin/env bash
# Update the page's version and release date in _config.yml from the latest
# CodeIgniter 3 Extended GitHub release. Used by the deploy workflow before
# Jekyll builds the site.

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

REPO="codeigniter3-extended/codeigniter"
API_URL="https://api.github.com/repos/${REPO}/releases/latest"

AUTH_HEADER=()
if [ -n "${GITHUB_TOKEN:-}" ]; then
  AUTH_HEADER=(-H "Authorization: Bearer ${GITHUB_TOKEN}")
fi

echo "Fetching latest release info from ${API_URL}"
RELEASE_JSON="$(curl -fsSL --retry 3 "${AUTH_HEADER[@]}" \
  -H "Accept: application/vnd.github+json" \
  "$API_URL")"

printf '%s' "$RELEASE_JSON" | python3 -c '
import json
import re
import sys
from datetime import datetime

release = json.load(sys.stdin)
tag = str(release.get("tag_name") or "")
version = tag[1:] if tag.lower().startswith("v") else tag
if not version:
    raise SystemExit("Could not determine version from latest release")

published = str(release.get("published_at") or "")
date = ""
if published:
    dt = datetime.fromisoformat(published.replace("Z", "+00:00"))
    month = dt.strftime("%B")
    date = f"{month} {dt.day}, {dt.year}"

path = "_config.yml"
with open(path, encoding="utf-8") as fh:
    text = fh.read()

text, version_count = re.subn(
    r"(?m)^version:[^\n]*$", f"version: \"{version}\"", text, count=1
)
date_count = 1
if date:
    text, date_count = re.subn(
        r"(?m)^release_date:[^\n]*$", f"release_date: \"{date}\"", text, count=1
    )

if version_count != 1 or date_count != 1:
    raise SystemExit("Could not update version/release_date in _config.yml")

with open(path, "w", encoding="utf-8") as fh:
    fh.write(text)

print(f"Updated _config.yml: version={version}" + (f", release_date={date}" if date else ""))
'
