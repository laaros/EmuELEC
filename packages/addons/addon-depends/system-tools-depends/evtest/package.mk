# SPDX-License-Identifier: GPL-2.0
# Copyright (C) 2016-present Team LibreELEC (https://libreelec.tv)

PKG_NAME="evtest"
PKG_VERSION="1.35"
PKG_SHA256=""
PKG_URL="https://gitlab.freedesktop.org/libevdev/evtest/-/archive/evtest-1.35/evtest-evtest-1.35.tar.gz"
PKG_SECTION="tools"
PKG_DEPENDS_TARGET="toolchain"
PKG_TOOLCHAIN="manual"

unpack() {
  rm -rf ${PKG_BUILD}
  mkdir -p ${PKG_BUILD}
  curl -L ${PKG_URL} | tar xz --strip-components=1 -C ${PKG_BUILD}
}

build_target() {
  true
}

makeinstall_target() {
  cd ${PKG_BUILD}
  autoreconf -vfi
  ./configure --host=${TARGET_NAME} --build=${HOST_NAME} --prefix=/usr
  
  # KLUCZ: Budujemy tylko binarkę, ignorując problematyczny dokument XML/asciidoc
  make evtest -j${PARALLEL_JOBS}
  
  # Ręczna instalacja
  mkdir -p ${INSTALL}/usr/bin
  cp evtest ${INSTALL}/usr/bin/
}
