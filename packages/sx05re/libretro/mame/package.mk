# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2019 Trond Haugland (trondah@gmail.com)

PKG_NAME="mame"
PKG_VERSION="a90e86e100f79533f257ac2b30ccefe26a76daad"
# Czyścimy hash, ponieważ dla metody git nie jest on w ten sposób weryfikowany
PKG_SHA256=""
PKG_ARCH="any"
PKG_LICENSE="GPLv2"
PKG_SITE="https://github.com/libretro/mame"
# ZMIANA: Kierujemy na repozytorium .git zamiast na archiwum tar.gz
PKG_URL="${PKG_SITE}.git"
PKG_DEPENDS_TARGET="toolchain zlib flac sqlite expat"
PKG_SECTION="libretro"
PKG_SHORTDESC="MAME - Multiple Arcade Machine Emulator"
PKG_TOOLCHAIN="make"

pre_configure_target() {
  PTR64="1"
  NOASM="0"

  if [ "${ARCH}" == "arm" ]; then
    NOASM="1"
  fi

  PKG_MAKE_OPTS_TARGET="REGENIE=1 \
                        VERBOSE=1 \
                        NOWERROR=1 \
                        OPENMP=1 \
                        CROSS_BUILD=1 \
                        TOOLS=0 \
                        RETRO=1 \
                        PTR64=${PTR64} \
                        NOASM=${NOASM} \
                        PYTHON_EXECUTABLE=python3 \
                        CONFIG=libretro \
                        LIBRETRO_OS=unix \
                        LIBRETRO_CPU=arm64 \
                        PLATFORM=arm64 \
                        ARCH= \
                        TARGET=mame \
                        SUBTARGET=mame \
                        OPTIMIZE=fast \
                        OSD=retro \
                        USE_SYSTEM_LIB_EXPAT=1 \
                        USE_SYSTEM_LIB_ZLIB=1 \
                        USE_SYSTEM_LIB_FLAC=1 \
                        USE_SYSTEM_LIB_SQLITE3=1"

  export ARCHOPTS="-D__aarch64__ -DASMJIT_BUILD_X86"

  sed -i "s/-static-libstdc++//g" scripts/genie.lua

  unset ARCH
  unset DISTRO
  unset PROJECT
}

make_target() {
  # OPTYMALIZACJA: MAME wymaga ogromnej ilości RAM przy linkowaniu (nawet 4GB+ na wątek).
  # Ograniczamy kompilację do -j2, aby uniknąć błędów Out-Of-Memory i "zamrożenia" laptopa.
  make ${PKG_MAKE_OPTS_TARGET} OVERRIDE_CC=${CC} OVERRIDE_CXX=${CXX} OVERRIDE_LD=${LD} AR=${AR} ${MAKEFLAGS} -j2
}

makeinstall_target() {
  mkdir -p ${INSTALL}/usr/lib/libretro
  cp *.so ${INSTALL}/usr/lib/libretro/
  mkdir -p ${INSTALL}/usr/config/retroarch/savefiles/mame/hi
  cp plugins/hiscore/hiscore.dat ${INSTALL}/usr/config/retroarch/savefiles/mame/hi
  mkdir -p ${INSTALL}/usr/config/emuelec/configs/mame
  cp -rf ${PKG_DIR}/config/* ${INSTALL}/usr/config/emuelec/configs/mame
  mkdir -p ${INSTALL}/usr/config/emuelec/configs/mame/hash
  cp -rf $PKG_BUILD/hash/fmtowns_cd.xml ${INSTALL}/usr/config/emuelec/configs/mame/hash
  cp -rf $PKG_BUILD/hash/apple*.xml ${INSTALL}/usr/config/emuelec/configs/mame/hash
  mkdir -p ${INSTALL}/usr/bin
  cp -rf ${PKG_DIR}/scripts/* ${INSTALL}/usr/bin
}
