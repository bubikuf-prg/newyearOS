#!/usr/bin/env bash
# Installs the dependencies needed to build the NewYear OS ISO on Arch Linux.
set -euo pipefail

pacman -Sy --needed --noconfirm \
  arch-install-scripts \
  archiso \
  bash \
  dosfstools \
  e2fsprogs \
  gnupg \
  grub \
  jq \
  libarchive \
  libisoburn \
  mtools \
  openssl \
  squashfs-tools \
  zsync \
  coreutils \
  util-linux \
  file \
  xz \
  zstd

echo "Build dependencies installed. Now run: sudo ./scripts/build.sh"
