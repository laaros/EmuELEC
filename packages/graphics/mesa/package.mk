PKG_NAME="mesa"
if [ "${DEVICE}" = "RPi5" ]; then
  PKG_VERSION="23.2.1"
  PKG_SHA256="894ce2f4a1c2e76177cdd2284620192d0da3066b243eec2fbb1d7cf37f13042c"
else
  PKG_VERSION="22.3.7"
  PKG_SHA256="894ce2f4a1c2e76177cdd2284620192d0da3066b243eec2fbb1d7cf37f13042c"
fi
PKG_LICENSE="OSS"
PKG_SITE="http://www.mesa3d.org/"
PKG_URL="http://distro.ibiblio.org/tinycorelinux/14.x/x86_64/tcz/src/xorg/mesa-22.3.7.tar.xz"
PKG_DEPENDS_TARGET="toolchain expat libdrm Mako:host wayland wayland-protocols"
PKG_LONGDESC="Mesa graphics library - Fix for kmsro/dri3"

get_graphicdrivers

# Zachowujemy swrast, aby zapobiec bledom zaleznosci Vulkan
MESA_DRIVERS="panfrost,lima,swrast"
[ -n "${GALLIUM_DRIVERS}" ] && MESA_DRIVERS="${MESA_DRIVERS},${GALLIUM_DRIVERS// /,}"

# Zmieniamy platforms na wayland i wlaczamy dri3, aby spelnic wymogi kmsro
PKG_MESON_OPTS_TARGET="-Dgallium-drivers=${MESA_DRIVERS} \
                       -Dshared-glapi=enabled \
                       -Dopengl=true \
                       -Dgbm=enabled \
                       -Degl=enabled \
                       -Dplatforms=wayland \
                       -Ddri3=enabled \
                       -Dglx=disabled \
                       -Dgles1=disabled \
                       -Dgles2=enabled \
                       -Dshader-cache=enabled \
                       -Dbuild-tests=false \
                       -Dvulkan-drivers="

if [ "${DEVICE}" = "RPi5" ]; then
  PKG_MESON_OPTS_TARGET+=" -Ddraw-use-llvm=false"
else
  PKG_MESON_OPTS_TARGET+=" -Ddri-drivers="
fi
