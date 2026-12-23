#!/bin/bash

set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <deb-package-root>" >&2
  exit 2
fi

PACKAGE_DIR="$1"
SCRIPT_DIR="$(dirname "$0")"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
WHISPER_VERSION="v1.7.6"
SOURCE_DIR="${PROJECT_DIR}/build/third_party/whisper.cpp-${WHISPER_VERSION}"
BUILD_DIR="${PROJECT_DIR}/build/whisper.cpp-${WHISPER_VERSION}-cpu"

for tool in git cmake c++; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "Missing build tool '$tool'. Install build-essential, cmake, and git." >&2
    exit 1
  fi
done

mkdir -p "$(dirname "${SOURCE_DIR}")"
if [[ ! -d "${SOURCE_DIR}/.git" ]]; then
  git clone --depth 1 --branch "${WHISPER_VERSION}" \
    https://github.com/ggml-org/whisper.cpp.git "${SOURCE_DIR}"
else
  git -C "${SOURCE_DIR}" fetch --depth 1 origin \
    "refs/tags/${WHISPER_VERSION}:refs/tags/${WHISPER_VERSION}"
  git -C "${SOURCE_DIR}" checkout --detach "${WHISPER_VERSION}"
fi

ACTUAL_VERSION="$(git -C "${SOURCE_DIR}" describe --tags --exact-match)"
if [[ "${ACTUAL_VERSION}" != "${WHISPER_VERSION}" ]]; then
  echo "Expected whisper.cpp ${WHISPER_VERSION}, got ${ACTUAL_VERSION}." >&2
  exit 1
fi

cmake -S "${SOURCE_DIR}" -B "${BUILD_DIR}" \
  -DCMAKE_BUILD_TYPE=Release \
  -DBUILD_SHARED_LIBS=OFF \
  -DWHISPER_BUILD_TESTS=OFF \
  -DWHISPER_BUILD_EXAMPLES=ON \
  -DWHISPER_BUILD_SERVER=OFF \
  -DGGML_OPENMP=OFF \
  -DGGML_NATIVE=OFF \
  -DGGML_SSE42=OFF \
  -DGGML_AVX=OFF \
  -DGGML_AVX2=OFF \
  -DGGML_BMI2=OFF \
  -DGGML_FMA=OFF \
  -DGGML_F16C=OFF
cmake --build "${BUILD_DIR}" --config Release --target whisper-cli --parallel 2

WHISPER_BINARY="${BUILD_DIR}/bin/whisper-cli"
if [[ ! -x "${WHISPER_BINARY}" ]]; then
  echo "whisper.cpp build completed without producing whisper-cli." >&2
  exit 1
fi

install -D -m 0755 "${WHISPER_BINARY}" \
  "${PACKAGE_DIR}/usr/lib/reinplayer/libexec/whisper-cli"
install -D -m 0644 "${SOURCE_DIR}/LICENSE" \
  "${PACKAGE_DIR}/usr/share/doc/reinplayer/whisper.cpp.LICENSE"
