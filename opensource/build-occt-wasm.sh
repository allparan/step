#!/bin/bash
# Builds static OpenCascade for WebAssembly (iPhone / iPad / browser version).
# Usage: scripts/build-occt-wasm.sh [workdir]   (default ./occt; needs emsdk activated)
set -e
ROOT=${1:-$(cd "$(dirname "$0")/.." && pwd)/occt}
mkdir -p "$ROOT" && cd "$ROOT"
[ -d src ] || git clone --depth 1 --branch V7_9_3 https://github.com/Open-Cascade-SAS/OCCT.git src
# OCCT treats names made only of non-ASCII bytes (e.g. Korean) as empty.
grep -q 'UsefullLength() > 0' src/src/STEPCAFControl/STEPCAFControl_Reader.cxx && sed -i.bak 's/->UsefullLength() > 0/->Length() > 0/g' src/src/STEPCAFControl/STEPCAFControl_Reader.cxx || true
# WebAssembly has no signals. The setjmp based conversion is dead weight there and
# makes LLVM emit invalid code when combined with wasm exceptions.
grep -q '^#if defined(OCC_CONVERT_SIGNALS)$' src/src/Standard/Standard_ErrorHandler.hxx && sed -i.bak 's/^#if defined(OCC_CONVERT_SIGNALS)$/#if defined(OCC_CONVERT_SIGNALS) \&\& !defined(__EMSCRIPTEN__)/' src/src/Standard/Standard_ErrorHandler.hxx || true
emcmake cmake -S src -B build-wasm -G Ninja -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_CXX_FLAGS="-fwasm-exceptions -sSUPPORT_LONGJMP=wasm" -DCMAKE_C_FLAGS="-fwasm-exceptions -sSUPPORT_LONGJMP=wasm" \
  -DCMAKE_CXX_FLAGS_RELEASE="-O2 -DNDEBUG" -DBUILD_LIBRARY_TYPE=Static \
  -DBUILD_MODULE_FoundationClasses=OFF -DBUILD_MODULE_ModelingData=OFF \
  -DBUILD_MODULE_ModelingAlgorithms=OFF -DBUILD_MODULE_Visualization=OFF \
  -DBUILD_MODULE_ApplicationFramework=OFF -DBUILD_MODULE_DataExchange=OFF \
  -DBUILD_MODULE_Draw=OFF -DBUILD_DOC_Overview=OFF \
  -DBUILD_ADDITIONAL_TOOLKITS="TKDESTEP;TKXCAF;TKMesh" \
  -DUSE_FREETYPE=OFF -DUSE_TK=OFF -DUSE_TCL=OFF -DUSE_OPENGL=OFF -DUSE_GLES2=OFF \
  -DUSE_XLIB=OFF -DUSE_FREEIMAGE=OFF -DUSE_RAPIDJSON=OFF -DUSE_TBB=OFF -DUSE_VTK=OFF
cmake --build build-wasm --target TKDESTEP TKXCAF TKMesh
