# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2021-present Shanti Gilbert (https://github.com/shantigilbert)

PKG_NAME="mupen64plus-nx-alt"
PKG_VERSION="3a676196500545b637b83cb19fb393d2359e1f9d"
PKG_SHA256="da66c56ab81b4b768e7fdbdaead4ef3935238090b6f3c38ca9632027d80e06e6"
PKG_REV="1"
PKG_ARCH="any"
PKG_LICENSE="GPLv2"
PKG_SITE="https://github.com/libretro/mupen64plus-libretro-nx"
# Używamy tarballa, aby scripts/get nie odpalało automatycznie submodułów
PKG_URL="${PKG_SITE}/archive/${PKG_VERSION}.tar.gz"
PKG_DEPENDS_TARGET="toolchain nasm:host ${OPENGLES}"
PKG_SECTION="libretro"
PKG_LONGDESC="Improved mupen64plus libretro core reimplementation"
PKG_TOOLCHAIN="make"
PKG_BUILD_FLAGS="-lto"
PKG_EE_UPDATE=no

pre_configure_target() {
  echo "--- CHIRURGIA SUBMODUŁÓW MUPENA V5 (DUMMY URL BYPASS) ---"
  cd ${PKG_BUILD}

  if [ ! -d ".git" ]; then
    git init
    git remote add origin ${PKG_SITE}.git
    git fetch --depth 1 origin ${PKG_VERSION}
    git reset --hard FETCH_HEAD
    
    # KLUCZ: Wstrzykujemy brakujący URL bezpośrednio do konfiguracji Gita, 
    # żeby przestał rzucać błędem "No url found" przed startem.
    git config submodule."mupen64plus-rsp-paraLLEl/lightning/gnulib".url "https://github.com/coreutils/gnulib.git"
    git config submodule."mupen64plus-rsp-paraLLEl/lightning/gnulib".update none

    echo "--- Przywracanie patchy systemowych ---"
    for patch_file in ${PKG_DIR}/patches/*.patch; do
      if [ -f "$patch_file" ]; then
        echo "Nakładam ponownie: $(basename $patch_file)"
        patch -p1 < "$patch_file"
      fi
    done
  fi

  # Teraz Git powinien pozwolić na dociągnięcie reszty bez wywrotki
  echo "--- Pobieram niezbędne submodułu ---"
  git submodule update --init --recursive --depth 1 || echo "Omijam brakujące ogniwa, buduję z tego co jest..."

  sed -e "s|^GIT_VERSION ?.*$|GIT_VERSION := \" ${PKG_VERSION:0:7}\"|" -i Makefile
 
  PKG_MAKE_OPTS_TARGET+=" HAVE_PARALLEL_RDP=1 HAVE_PARALLEL_RSP=1 HAVE_THR_AL=1 LLE=1"

  if [ "${ARCH}" = "arm" ]; then
    if [ "${DEVICE}" = "Amlogic-old" ]; then
      PKG_MAKE_OPTS_TARGET+=" platform=emuelec BOARD=OLD32BIT"
    elif [ "${DEVICE}" = "OdroidGoAdvance" ] || [ "${DEVICE}" = "GameForce" ]; then
      sed -i "s|cortex-a53|cortex-a35|g" Makefile
      PKG_MAKE_OPTS_TARGET+=" platform=odroidgoa"
    elif [ "${DEVICE}" = "OdroidM1" ] || [ "${DEVICE}" = "RK356x" ]; then
      PKG_MAKE_OPTS_TARGET+=" platform=emuelec BOARD=NGRK32BIT"
    else
      PKG_MAKE_OPTS_TARGET+=" platform=AMLG12B"
    fi
  else
    if [ "${DEVICE}" = "Amlogic-old" ]; then 
      PKG_MAKE_OPTS_TARGET+=" platform=emuelec BOARD=OLD"
    elif [ "${DEVICE}" = "OdroidM1" ] || [ "${DEVICE}" = "RK356x" ]; then
      PKG_MAKE_OPTS_TARGET+=" platform=emuelec BOARD=NGRK"
    elif [ "${DEVICE}" = "OdroidGoAdvance" ] || [ "${DEVICE}" = "GameForce" ]; then
      PKG_MAKE_OPTS_TARGET+=" platform=emuelec BOARD=NGHH"
    else
      PKG_MAKE_OPTS_TARGET+=" platform=odroid64 BOARD=N2"
    fi
  fi
}

makeinstall_target() {
  mkdir -p ${INSTALL}/usr/lib/libretro
  cp mupen64plus_next_libretro.so ${INSTALL}/usr/lib/libretro/mupen64plus_next_alt_libretro.so
}
