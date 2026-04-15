# SPDX-License-Identifier: GPL-2.0
# Copyright (C) 2016-present Team LibreELEC (https://libreelec.tv)

PKG_NAME="unclutter"
PKG_VERSION="1.09"
PKG_SHA256="dfc0e4f22dd2398f91206e82c2a193a635a7fa5c1e03910db476cb2a8cf4f084"
PKG_LICENSE="Public Domain"
PKG_SITE="https://sourceforge.net/projects/unclutter/"
PKG_URL="https://deb.debian.org/debian/pool/main/u/unclutter/unclutter_8.orig.tar.gz"
PKG_DEPENDS_TARGET="toolchain libX11"
PKG_LONGDESC="Unclutter runs in the background of an X11 session and hides the X11 Cursor."

make_target() {
  rm -f Makefile
  LDFLAGS="${LDFLAGS} -lX11" ${MAKE} unclutter
}

makeinstall_target() {
  mkdir -p ${INSTALL}/usr/bin
  install -m 755 unclutter ${INSTALL}/usr/bin/
}
