#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

VERSION="2.0.0"
NAME="IR-MB-Red-Protocol-v${VERSION}"
ARCHIVE="${NAME}.tar.gz"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo " IR-MB // RED PROTOCOL"
echo " RELEASE BUILDER V${VERSION}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

FILES=(
    color-schemes
    look-and-feel
    panel-colorizer
    plasma-style
    screenshots
    scripts
    sddm
    install.sh
    build.sh
    README.md
    README.fa.md
    CHANGELOG.md
    LICENSE
)

for extra in THIRD_PARTY_NOTICES.md LICENSES; do
    if [[ -e "$extra" ]]; then
        FILES+=("$extra")
    fi
done

for item in "${FILES[@]}"; do
    if [[ ! -e "$item" ]]; then
        echo "[ERROR] Missing: $item"
        exit 1
    fi
done

mkdir -p dist

if [[ -e "dist/$ARCHIVE" || -e "dist/$ARCHIVE.sha256" ]]; then
    echo "[STOP] Release already exists."
    exit 1
fi

echo "[BUILD] Creating release archive..."

TMP=$(mktemp -d "$PWD/dist/.release.XXXXXXXX")
trap "rm -rf -- "$TMP"" EXIT

tar -czf "$TMP/$ARCHIVE"     --transform="s,^,${NAME}/,"     --exclude="__pycache__"     --exclude="*.pyc"     --exclude="*.pyo"     --exclude="*.bak"     --exclude="*.old"     --exclude="*.tmp"     --exclude="*.log"     --exclude=".directory"     --exclude=".env*"     --exclude="*.key"     --exclude="*.pem"     --exclude="screenshots/raw"     --exclude="*~"     "${FILES[@]}"

echo "[VERIFY] Checking archive..."

gzip -t "$TMP/$ARCHIVE"
tar -tzf "$TMP/$ARCHIVE" > /dev/null

(
    cd "$TMP"
    sha256sum "$ARCHIVE" > "$ARCHIVE.sha256"
    sha256sum -c "$ARCHIVE.sha256"
)

mv "$TMP/$ARCHIVE" "$TMP/$ARCHIVE.sha256" dist/

echo "[OK] Release archive created."
echo "[OK] SHA256 generated."
echo "[OK] Archive integrity verified."

du -h "dist/$ARCHIVE"
echo "Hello, friend."
