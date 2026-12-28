#!/bin/bash
# Relinks libstepconv.so against your own OCCT build.
# For Pureobom set OBJECTS=objects-android-arm64-pureobom.
# Usage: ANDROID_NDK=/path/ndk/27.3.13750724 ./relink-android.sh <work folder given to build-occt.sh>
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
LIBS=$(find "$1/install-arm64-v8a" -name 'libTK*.a')
"$ANDROID_NDK"/toolchains/llvm/prebuilt/*/bin/aarch64-linux-android29-clang++ -shared -static-libstdc++ \
  -Wl,-soname,libstepconv.so -Wl,-z,max-page-size=16384 -Wl,--gc-sections -Wl,--no-undefined -o libstepconv.so \
  "$HERE"/${OBJECTS:-objects-android-arm64}/*.o -Wl,--start-group $LIBS -Wl,--end-group -llog
"$ANDROID_NDK"/toolchains/llvm/prebuilt/*/bin/llvm-strip libstepconv.so
