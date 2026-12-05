#!/bin/bash
#
# Personal macOS build of Raze with local patches (branch "snake").
#
# Usage:
#   tools/macos/build-snake.sh              build the current checkout
#   tools/macos/build-snake.sh <ref>        rebase "snake" onto <ref> first,
#                                           e.g. a release tag like 1.12.0 or origin/master
#
# Result: build/dist/raze.app, a self-contained Apple Silicon app bundle.
#
# Notes on non-obvious choices:
# - ZMusic is built WITHOUT vcpkg: its pinned vcpkg baseline pulls zlib 1.2.13,
#   which does not compile with current macOS SDKs.
# - ZMusic must link libsndfile and mpg123 directly (DYN_*=OFF). By default it
#   dlopen()s them at runtime, which fails for Homebrew paths and silences all
#   sound effects while MIDI music keeps playing.
# - dylibbundler copies the Homebrew libraries into the bundle but leaves a
#   duplicate rpath and drops @executable_path, which MoltenVK in
#   Contents/MacOS needs; both are repaired below.

set -euo pipefail

ZMUSIC_TAG="1.1.14"
BREW_PACKAGES=(cmake ninja pkg-config autoconf automake autoconf-archive libtool nasm
	glib libsndfile mpg123 dylibbundler)

REPO_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
BUILD_DIR="$REPO_DIR/build"
TARGET_REF="${1:-}"

step() { printf '\n==> %s\n' "$*"; }

cd "$REPO_DIR"

# --- 1. Optionally move the patches onto a new upstream version -------------
if [ -n "$TARGET_REF" ]; then
	if [ "$(git branch --show-current)" != "snake" ]; then
		echo "Rebasing needs the 'snake' branch checked out." >&2
		exit 1
	fi
	if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
		echo "Working tree has uncommitted changes; commit or stash them first." >&2
		exit 1
	fi
	step "Fetching upstream and rebasing snake onto $TARGET_REF"
	git fetch origin --tags
	if ! git rebase "$TARGET_REF"; then
		echo
		echo "Rebase stopped on a conflict. Resolve it, run 'git rebase --continue'," >&2
		echo "then start this script again without an argument." >&2
		exit 1
	fi
fi

# --- 2. Tools and libraries --------------------------------------------------
step "Checking Homebrew packages"
for package in "${BREW_PACKAGES[@]}"; do
	brew list --versions "$package" >/dev/null || brew install "$package"
done

mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

if [ ! -d vcpkg ]; then
	step "Cloning vcpkg"
	git clone https://github.com/microsoft/vcpkg
fi
[ -x vcpkg/vcpkg ] || ./vcpkg/bootstrap-vcpkg.sh -disableMetrics

# --- 3. ZMusic ---------------------------------------------------------------
if [ ! -d zmusic ]; then
	step "Cloning ZMusic"
	git clone https://github.com/zdoom/zmusic
fi
git -C zmusic fetch --tags --quiet
git -C zmusic checkout --quiet "$ZMUSIC_TAG"

step "Building ZMusic $ZMUSIC_TAG"
cmake -S zmusic -B zmusic/build -G Ninja \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_OSX_DEPLOYMENT_TARGET=12.0 \
	-DCMAKE_INSTALL_PREFIX="$BUILD_DIR/zmusic-install" \
	-DCMAKE_PREFIX_PATH=/opt/homebrew \
	-DDYN_SNDFILE=OFF -DDYN_MPG123=OFF
cmake --build zmusic/build
cmake --install zmusic/build

# --- 4. Raze -----------------------------------------------------------------
step "Building Raze"
cmake -S "$REPO_DIR" -B raze -G Ninja \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_TOOLCHAIN_FILE="$BUILD_DIR/vcpkg/scripts/buildsystems/vcpkg.cmake" \
	-DVCPKG_INSTALLED_DIR="$BUILD_DIR/vcpkg_installed" \
	-DMOLTENVK_VCPKG=ON -DOPENAL_SOFT_VCPKG=ON -DDYN_OPENAL=OFF \
	-DCMAKE_PREFIX_PATH="$BUILD_DIR/zmusic-install"
cmake --build raze

# --- 5. Self-contained app bundle -------------------------------------------
step "Bundling build/dist/raze.app"
rm -rf dist
mkdir dist
cp -R raze/raze.app dist/
APP="dist/raze.app"
EXECUTABLE="$APP/Contents/MacOS/raze"
FRAMEWORKS_RPATH="@executable_path/../Frameworks/"

dylibbundler -od -b -x "$EXECUTABLE" -d "$APP/Contents/Frameworks/" \
	-p "$FRAMEWORKS_RPATH" -s "$BUILD_DIR/zmusic-install/lib" >/dev/null

# Count how often an rpath appears in the executable.
rpath_count() { otool -l "$EXECUTABLE" | grep -c "path $1 (" || true; }

# Keep exactly one Frameworks rpath and make sure @executable_path is present.
while [ "$(rpath_count "$FRAMEWORKS_RPATH")" -gt 1 ]; do
	install_name_tool -delete_rpath "$FRAMEWORKS_RPATH" "$EXECUTABLE" 2>/dev/null
done
if [ "$(rpath_count "@executable_path")" -eq 0 ]; then
	install_name_tool -add_rpath "@executable_path" "$EXECUTABLE" 2>/dev/null
fi

# Fail if anything still points at Homebrew or the build tree.
for binary in "$EXECUTABLE" "$APP"/Contents/Frameworks/*.dylib; do
	if otool -L "$binary" | tail -n +2 | grep -qE "/opt/homebrew|$BUILD_DIR"; then
		echo "Unbundled dependency left in $binary" >&2
		exit 1
	fi
done

codesign --force --deep --sign - "$APP" 2>/dev/null
codesign --verify --deep "$APP"

step "Done: $BUILD_DIR/$APP ($(git -C "$REPO_DIR" describe --tags --always))"
