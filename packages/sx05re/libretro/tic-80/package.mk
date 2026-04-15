# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2020-present Shanti Gilbert (https://github.com/shantigilbert)

PKG_NAME="tic-80"
PKG_VERSION="a2c875f7275541e7724199ce8e504fb578b819a6"
PKG_LICENSE="MIT"
PKG_SITE="https://github.com/nesbox/TIC-80"
PKG_URL="${PKG_SITE}.git"
PKG_DEPENDS_TARGET="toolchain"
PKG_LONGDESC="TIC-80 is a fantasy computer for making, playing and sharing tiny games."
GET_HANDLER_SUPPORT="git"
PKG_GIT_CLONE_SUBMODULES="yes"

# Wracamy do podstaw, wyłączamy to, co generuje konflikty
PKG_CMAKE_OPTS_TARGET="-DBUILD_LIBRETRO=ON \
                       -DBUILD_PLAYER=OFF \
                       -DBUILD_SDL=OFF \
                       -DPREFER_SYSTEM_LIBRARIES=OFF \
                       -DCMAKE_BUILD_TYPE=Release \
                       -DBUILD_WITH_JANET=Off \
                       -DBUILD_STATIC=On"

pre_configure_target() {
  echo "--- CHIRURGICZNA NAPRAWA ZIP I SDL2 ---"
  cd ${PKG_BUILD}
  
  # 1. Submoduły (wasm3 już masz, więc pójdzie szybko)
  git submodule update --init --recursive
  
  # 2. NAPRAWA ZIP: Wymuszamy użycie lokalnego nagłówka zamiast systemowego <zip.h>
  # Zmieniamy #include <zip.h> na #include "../../vendor/zip/src/zip.h" w pliku console.c
  if [ -f src/studio/screens/console.c ]; then
    sed -i 's|#include <zip.h>|#include "../../vendor/zip/src/zip.h"|g' src/studio/screens/console.c
  fi

  # 3. FIX na SDL2 (zostawiamy, żeby nie wrócił błąd in-tree)
  if [ -f vendor/sdl2/CMakeLists.txt ]; then
    sed -i 's/FATAL_ERROR "Prevented in-tree build./STATUS "Bypassing in-tree build./g' vendor/sdl2/CMakeLists.txt
  fi
  
  rm -rf vendor/sdl2/CMakeFiles
}

makeinstall_target() {
  mkdir -p ${INSTALL}/usr/lib/libretro
  # Ścieżka potwierdzona Twoim poleceniem find:
  cp ${PKG_BUILD}/bin/tic80_libretro.so ${INSTALL}/usr/lib/libretro/tic80_libretro.so
}
