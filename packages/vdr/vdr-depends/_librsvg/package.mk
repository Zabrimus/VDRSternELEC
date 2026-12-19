# SPDX-License-Identifier: GPL-2.0-or-later

PKG_NAME="_librsvg"
PKG_VERSION="2.63.5"
PKG_SHA256="66c5f04477d5a7b12da2d14fc7d7f4773b43ad3db77746d97d5d4c53c9858b2d"
PKG_LICENSE="LGPL 2.1"
PKG_SITE="https://gitlab.gnome.org/GNOME/librsvg.git"
PKG_URL="https://download.gnome.org/sources/librsvg/2.63/librsvg-${PKG_VERSION}.tar.xz"
PKG_DEPENDS_HOST=""
PKG_DEPENDS_TARGET="toolchain cairo _rust pango glib libjpeg-turbo libpng jasper shared-mime-info tiff freetype gdk-pixbuf libxml2 harfbuzz"
PKG_DEPENDS_CONFIG="shared-mime-info pango pango"
PKG_LONGDESC="A library to render SVG images to Cairo surfaces."
PKG_TOOLCHAIN="meson"
PKG_BUILD_FLAGS="+speed"
PKG_DEPENDS_UNPACK="_rust"

CARGO_C_VERSION="0.10.28"

case "${TARGET_ARCH}" in
  aarch64) RUST_TARGET_TRIPLE="aarch64-unknown-linux-gnu" ;;
  arm)     RUST_TARGET_TRIPLE="armv7-unknown-linux-gnueabihf" ;;
  x86_64)  RUST_TARGET_TRIPLE="x86_64-unknown-linux-gnu" ;;
esac

PKG_MESON_OPTS_TARGET="--prefix=/usr/local \
                       --bindir=/usr/local/bin \
                       --libdir=/usr/local/lib \
                       --libexecdir=/usr/local/bin \
                       --sbindir=/usr/local/sbin \
                       -Ddefault_library=shared \
                       -Dtriplet=${RUST_TARGET_TRIPLE} \
                       -Dintrospection=disabled \
                       -Dpixbuf=enabled \
                       -Dpixbuf-loader=disabled \
                       -Drsvg-convert=disabled \
                       -Ddocs=disabled \
                       -Dvala=disabled \
                       -Dtests=false \
                       -Davif=disabled"

pre_configure_target() {
  local CARGO_C_DIR="${PKG_BUILD}/.cargo-c"
  if [ ! -x "${CARGO_C_DIR}/cargo-cbuild" ]; then
    mkdir -p "${CARGO_C_DIR}"
    curl -sSL "https://github.com/lu-zero/cargo-c/releases/download/v${CARGO_C_VERSION}/cargo-c-$(uname -m)-unknown-linux-musl.tar.gz" \
      | tar xz -C "${CARGO_C_DIR}" || exit 1
  fi


  local SAVED_CFLAGS="${CFLAGS}"
  . "$(get_build_dir _rust)/cargo/env"
  export CFLAGS="${SAVED_CFLAGS} -I${SYSROOT_PREFIX}/usr/local/include"

  export PATH="${CARGO_C_DIR}:${SYSROOT_PREFIX}/usr/local/bin:${PATH}"
  export CPPFLAGS="${CPPFLAGS} -I${SYSROOT_PREFIX}/usr/include"
  export LDFLAGS="$(echo ${LDFLAGS} | sed -e "s|-Wl,--as-needed||") -L${SYSROOT_PREFIX}/usr/local/lib"

  export PKG_CONFIG_PATH="$(get_install_dir shared-mime-info)/usr/share/pkgconfig":"$(get_install_dir pango)/usr/lib/pkgconfig":"$(get_install_dir libXft)/usr/lib/pkgconfig":${PKG_CONFIG_PATH}
}
