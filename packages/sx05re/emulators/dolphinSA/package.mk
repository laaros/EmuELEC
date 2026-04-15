PKG_NAME="dolphinSA"
PKG_VERSION="3c4d4fcd09173ea070dc812ab5d64ca3a3af5f29"
PKG_ARCH="aarch64"
PKG_LICENSE="GPLv2"
PKG_SITE="https://github.com/dolphin-emu/dolphin"
PKG_URL="${PKG_SITE}.git"
PKG_DEPENDS_TARGET="toolchain qt-everywhere libevdev mesa ffmpeg"
PKG_LONGDESC="Dolphin is a GameCube / Wii emulator."
PKG_BUILD_FLAGS="lto"

PKG_CMAKE_OPTS_TARGET="-DENABLE_LTO=ON \
                        -DCMAKE_EXE_LINKER_FLAGS='-fuse-ld=bfd' \
                        -DCMAKE_SHARED_LINKER_FLAGS='-fuse-ld=bfd' \
                        -DDISTRIBUTOR='EmuELEC' \
                        -DBUILD_SHARED_LIBS=OFF \
                        -DTHREADS_PTHREAD_ARG=OFF \
                        -DENABLE_FBDEV=ON \
                        -DENABLE_EGL=ON \
                        -DENABLE_X11=OFF \
                        -DENABLE_NOGUI=ON \
                        -DUSE_DISCORD_PRESENCE=OFF \
                        -DENABLE_QT=OFF \
                        -DCMAKE_BUILD_TYPE=Release"

pre_configure_target() {
  cd ${PKG_BUILD}
  git submodule update --init --recursive
  export CXXFLAGS="`echo ${CXXFLAGS} | sed -e "s|-O.|-O3|g"`"
  export CFLAGS="`echo ${CFLAGS} | sed -e "s|-O.|-O3|g"`"
}

makeinstall_target() {
  mkdir -p ${INSTALL}/usr/bin
  DOLPHIN_BIN=$(find ${PKG_BUILD} -name "dolphin-emu*" -type f -executable | grep -v "\.o" | head -n 1)
  if [ ! -z "${DOLPHIN_BIN}" ]; then
    cp -rf ${DOLPHIN_BIN} ${INSTALL}/usr/bin/dolphin-emu-nogui
  else
    exit 1
  fi
  cp -rf ${PKG_DIR}/scripts/* ${INSTALL}/usr/bin
  mkdir -p ${INSTALL}/usr/config/emuelec/configs/dolphin-emu
  if [ -d "${PKG_BUILD}/Data/Sys" ]; then
    cp -rf ${PKG_BUILD}/Data/Sys/* ${INSTALL}/usr/config/emuelec/configs/dolphin-emu
  fi
  cp -rf ${PKG_DIR}/config/* ${INSTALL}/usr/config/emuelec/configs/dolphin-emu
}
