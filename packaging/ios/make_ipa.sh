#!/bin/bash
# Builds lmrecomp.app for iOS and packs it as an .ipa for a sideloading tool (docs/IOS.md).
#   packaging/ios/make_ipa.sh <main.dol> [GLME01|GLMP01|GLMJ01]
#   LM_IOS_ICON=<image>: an image of your own for the app icon
# Needs: Xcode, cmake, ninja, rustup with the aarch64-apple-ios target, and the macOS build's lmrecompile
# (cmake --build build/macos-clang --target lmrecompile).
set -euo pipefail
cd "$(dirname "$0")/../.."
DOL=${1:?usage: make_ipa.sh <main.dol> [version]}
VER=${2:-GLME01}
HOST=$PWD/build/macos-clang/lmrecompile
[ -x "$HOST" ] || { echo "build the macOS lmrecompile first: cmake --preset macos-clang && cmake --build build/macos-clang --target lmrecompile"; exit 1; }
export IPHONEOS_DEPLOYMENT_TARGET=16.0
cmake --preset ios -DLM_DOL="$DOL" -DLM_DOL_VERSION="$VER" -DLM_HOST_RECOMPILE="$HOST" -DLM_IOS_ICON="${LM_IOS_ICON:-}"
cmake --build build/ios --target lmrecomp
APP=build/ios/lmrecomp.app
codesign --force --sign - --timestamp=none "$APP"
rm -rf build/ios/Payload && mkdir build/ios/Payload && cp -R "$APP" build/ios/Payload/
IPA=build/ios/LMRecompiled-$VER.ipa
rm -f "$IPA" && (cd build/ios && zip -qr "$(basename "$IPA")" Payload) && rm -rf build/ios/Payload
echo "$IPA ($(du -h "$IPA" | cut -f1)): install it with a sideloading tool, then put the disc image in the app's Documents folder"
