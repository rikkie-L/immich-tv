#!/usr/bin/env bash
# Build a signed release APK of Immich TV, to give to other people.
#
# Usage:
#   ./build-release.sh
#
# The first run creates your own signing key:
#   immich-tv/release.keystore   + immich-tv/release.properties
# Both stay out of git and out of the Docker image. BACK THEM UP: every
# update for the same people must be signed with this same key, or Android
# refuses to install it over the old version.
#
# Result: output/immich-tv-<version>.apk
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IMAGE_NAME="immich-tv-builder"
KEYSTORE="$SCRIPT_DIR/immich-tv/release.keystore"
PROPS="$SCRIPT_DIR/immich-tv/release.properties"
OUT_DIR="$SCRIPT_DIR/output"

command -v docker >/dev/null 2>&1 || { echo "ERROR: docker not found." >&2; exit 1; }

# Git Bash / MSYS2: give Docker "D:/..." paths and stop path rewriting.
host_path() { if command -v cygpath >/dev/null 2>&1; then cygpath -m "$1"; else echo "$1"; fi; }
export MSYS_NO_PATHCONV=1
REPO_MOUNT="$(host_path "$SCRIPT_DIR")"

echo "==> Building the builder image (SDK + Gradle cache)..."
docker build -t "$IMAGE_NAME" "$REPO_MOUNT"

# --- Signing key (first run only) ------------------------------------------
if [[ ! -f "$KEYSTORE" || ! -f "$PROPS" ]]; then
    echo ""
    echo "==> No release key yet. Creating one (first run only)."
    read -r -p "Your name (shown in the key, e.g. Rik): " KEY_NAME
    while true; do
        read -r -s -p "Choose a key password (min. 6 characters): " PW1; echo
        read -r -s -p "Repeat the password: " PW2; echo
        [[ "$PW1" == "$PW2" && ${#PW1} -ge 6 ]] && break
        echo "Passwords differ or are too short, try again."
    done
    docker run --rm -v "$REPO_MOUNT:/repo" "$IMAGE_NAME" \
        keytool -genkeypair -v \
            -keystore /repo/immich-tv/release.keystore \
            -alias immichtv -keyalg RSA -keysize 2048 -validity 10000 \
            -storepass "$PW1" -keypass "$PW1" \
            -dname "CN=${KEY_NAME:-Immich TV}, O=Immich TV" >/dev/null
    cat > "$PROPS" <<PROPS
storeFile=release.keystore
storePassword=$PW1
keyAlias=immichtv
keyPassword=$PW1
PROPS
    chmod 600 "$PROPS" 2>/dev/null || true
    echo "==> Key created: immich-tv/release.keystore"
    echo "    BACK UP release.keystore and release.properties (e.g. in your password manager)."
    echo ""
fi

# --- Build -----------------------------------------------------------------
# Build on a copy inside the container, so the source on the host stays untouched.
echo "==> Building the release APK..."
mkdir -p "$OUT_DIR"
docker run --rm -v "$REPO_MOUNT:/repo" "$IMAGE_NAME" sh -c '
    set -e
    rm -rf /build && cp -r /repo/immich-tv /build && cd /build
    rm -rf app/build .gradle
    sed -i "s/\r$//" ./gradlew && chmod +x ./gradlew
    ./gradlew assembleRelease --no-daemon -q
    VERSION=$(grep -oE "versionName = \"[^\"]+\"" app/build.gradle.kts | cut -d\" -f2)
    cp app/build/outputs/apk/release/app-release.apk "/repo/output/immich-tv-${VERSION}.apk"
    echo "/repo/output/immich-tv-${VERSION}.apk"
' | tail -1 | sed "s#^/repo/#$SCRIPT_DIR/#" | { read -r APK; echo "==> Done: $APK"; }
