#!/bin/bash
# Relinks stepconv.js and stepconv.wasm against your own OCCT build (Emscripten 4.0.23 on PATH).
# Usage: ./relink-wasm.sh <work folder given to build-occt-wasm.sh>
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
em++ -O2 -fwasm-exceptions -sSUPPORT_LONGJMP=wasm -sMODULARIZE -sEXPORT_NAME=createConverter -sENVIRONMENT=worker \
  -sALLOW_MEMORY_GROWTH -sINITIAL_MEMORY=64MB -sMAXIMUM_MEMORY=4GB -sSTACK_SIZE=16MB -sDYNAMIC_EXECUTION=0 \
  -sEXPORTED_RUNTIME_METHODS=ccall,FS,WORKERFS -lworkerfs.js "$HERE"/objects-wasm/*.o \
  -Wl,--start-group $(find "$1/build-wasm" -name 'libTK*.a') -Wl,--end-group -o stepconv.js
