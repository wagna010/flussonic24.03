#!/usr/bin/env bash
# Helper to publish the 6 .deb files as assets of GitHub Release v24.03.
# Requires `gh` CLI authenticated (`gh auth login`).
#
# Usage:
#   ./upload-release.sh /path/to/folder/with/debs
#
set -euo pipefail

SRC="${1:-.}"
TAG="${RELEASE_TAG:-v24.03}"
TITLE="${RELEASE_TITLE:-Flussonic 24.03}"

DEB_FILES=(
  "flussonic-erlang_26.1.2.3_all.deb"
  "flussonic_24.03_all.deb"
  "flussonic-python_23.08.10_all.deb"
  "flussonic-transcoder_23.02.0_all.deb"
  "flussonic-transcoder-base_23.02.0_all.deb"
  "flussonic-qsv_23.02.7_all.deb"
)

for f in "${DEB_FILES[@]}"; do
  if [[ ! -f "${SRC}/${f}" ]]; then
    echo "Missing: ${SRC}/${f}" >&2
    exit 1
  fi
done

if ! gh release view "$TAG" >/dev/null 2>&1; then
  echo "Creating release ${TAG}"
  gh release create "$TAG" --title "$TITLE" --notes "Flussonic 24.03 packages."
fi

echo "Uploading assets to release ${TAG}"
for f in "${DEB_FILES[@]}"; do
  echo "  -> ${f}"
  gh release upload "$TAG" "${SRC}/${f}" --clobber
done

echo "Done. Assets available at:"
echo "  https://github.com/$(gh repo view --json nameWithOwner -q .nameWithOwner)/releases/tag/${TAG}"
