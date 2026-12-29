#!/usr/bin/env bash
#
# build.sh — build the NewYear OS ISO locally on an Arch Linux machine.
#
# This script runs mkarchiso (vendored in ./archiso) against the custom
# profile in ./configs/newyearos and produces a bootable ISO in ./output/.
#
# Requirements:
#   - Arch Linux (rolling) with root access
#   - Build dependencies installed (see README)
#
# Usage:
#   sudo ./scripts/build.sh
#
set -euo pipefail

# Always operate from the repo root regardless of where the script is called
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${REPO_ROOT}"

WORK_DIR="${REPO_ROOT}/build/work"
OUT_DIR="${REPO_ROOT}/output"

mkdir -p "${WORK_DIR}" "${OUT_DIR}"

if [[ "$(id -u)" -ne 0 ]]; then
  echo "ERROR: this script must be run as root (mkarchiso needs root). Try: sudo $0" >&2
  exit 1
fi

echo "============================================================"
echo "  NewYear OS — building ISO"
echo "  profile:  configs/newyearos"
echo "  work dir: ${WORK_DIR}"
echo "  output:   ${OUT_DIR}"
echo "============================================================"

./archiso/mkarchiso \
  -o "${OUT_DIR}/" \
  -w "${WORK_DIR}/" \
  -m iso \
  -v \
  configs/newyearos

echo "============================================================"
echo "  Build complete."
echo "============================================================"
ls -lh "${OUT_DIR}"

echo
echo "Checksums:"
cd "${OUT_DIR}"
for f in *.iso; do
  sha256sum "${f}"
done
