PKG_NAME="megatools"
PKG_VERSION="1.10.x"
PKG_SHA256=""
PKG_URL=""
PKG_SECTION="target"
PKG_DEPENDS_TARGET="toolchain glib curl openssl"
PKG_TOOLCHAIN="manual"

unpack() {
  rm -rf ${PKG_BUILD}
  git clone --branch 1.10.x https://xff.cz/git/megatools ${PKG_BUILD}
}

build_target() {
  true # Wszystko robimy w fazie instalacji, żeby uniknąć czyszczenia między krokami
}

makeinstall_target() {
  cd ${PKG_BUILD}
  
  # 1. Przygotowanie i konfiguracja (jeśli nie ma Makefile)
  if [ ! -f Makefile ]; then
    autoreconf -vfi
    ./configure --host=${TARGET_NAME} \
                --build=${HOST_NAME} \
                --prefix=/usr \
                --without-fuse \
                A2X=/bin/true
  fi
  
  # 2. Kompilacja konkretnych binarek (ignorujemy błędy dokumentacji)
  make -i -j${PARALLEL_JOBS}
  
  # 3. RĘCZNA INSTALACJA
  mkdir -p ${INSTALL}/usr/bin
  
  # Szukamy binarek w całym folderze i kopiujemy je do celu
  echo "Szukam binarek i kopiuję..."
  for f in megacopy megadf megadl megaget megals megamkdir megaput megareg megarm; do
    find . -name "$f" -type f -exec cp {} ${INSTALL}/usr/bin/ \;
  done
  
  # Weryfikacja czy coś się skopiowało
  if [ -z "$(ls -A ${INSTALL}/usr/bin)" ]; then
    echo "❌ BŁĄD: Nie znaleziono żadnych skompilowanych plików!"
    exit 1
  fi
  
  echo "✅ Binarki zainstalowane pomyślnie."
}
