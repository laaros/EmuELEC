PKG_NAME="configtools"
PKG_VERSION="20403c5701973a4cbd7e0b4bbeb627fcd424a0f1"
PKG_SHA256=""
PKG_URL=""
PKG_SECTION="devel"
PKG_DEPENDS_HOST=""
PKG_TOOLCHAIN="manual"

unpack() {
  mkdir -p ${PKG_BUILD}
}

build_host() {
  true
}

makeinstall_host() {
  mkdir -p ${TOOLCHAIN}/configtools
  curl -sL https://raw.githubusercontent.com/gcc-mirror/gcc/master/config.guess -o ${TOOLCHAIN}/configtools/config.guess
  curl -sL https://raw.githubusercontent.com/gcc-mirror/gcc/master/config.sub -o ${TOOLCHAIN}/configtools/config.sub
  chmod +x ${TOOLCHAIN}/configtools/*
}
