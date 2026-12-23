#!/bin/bash
# Builds the static OpenCascade libraries the app links against.
# Usage: scripts/build-occt.sh [abi] [workdir]   (defaults: arm64-v8a, ./occt)
set -e
ABI=${1:-arm64-v8a}
ROOT=${2:-$(cd "$(dirname "$0")/.." && pwd)/occt}
NDK=${ANDROID_NDK:-$ANDROID_HOME/ndk/27.3.13750724}
mkdir -p "$ROOT" && cd "$ROOT"
[ -d src ] || git clone --depth 1 --branch V7_9_3 https://github.com/Open-Cascade-SAS/OCCT.git src
# OCCT treats names made only of non-ASCII bytes (e.g. Korean) as empty.
sed -i 's/->UsefullLength() > 0/->Length() > 0/g' src/src/STEPCAFControl/STEPCAFControl_Reader.cxx
cmake -S src -B build-$ABI -G Ninja \
  -DCMAKE_TOOLCHAIN_FILE="$NDK/build/cmake/android.toolchain.cmake" \
  -DANDROID_ABI=$ABI -DANDROID_PLATFORM=android-29 -DANDROID_STL=c++_static \
  -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$ROOT/install-$ABI" \
  -DBUILD_LIBRARY_TYPE=Static \
  -DBUILD_MODULE_FoundationClasses=OFF -DBUILD_MODULE_ModelingData=OFF \
  -DBUILD_MODULE_ModelingAlgorithms=OFF -DBUILD_MODULE_Visualization=OFF \
  -DBUILD_MODULE_ApplicationFramework=OFF -DBUILD_MODULE_DataExchange=OFF \
  -DBUILD_MODULE_Draw=OFF -DBUILD_DOC_Overview=OFF \
  -DBUILD_ADDITIONAL_TOOLKITS="TKDESTEP;TKXCAF;TKMesh" \
  -DUSE_FREETYPE=OFF -DUSE_TK=OFF -DUSE_TCL=OFF -DUSE_OPENGL=OFF -DUSE_GLES2=OFF \
  -DUSE_XLIB=OFF -DUSE_FREEIMAGE=OFF -DUSE_RAPIDJSON=OFF -DUSE_TBB=OFF -DUSE_VTK=OFF
cmake --build build-$ABI
cmake --install build-$ABI > /dev/null
