# SPDX-License-Identifier: GPL-2.0-or-later

PKG_NAME="_nats_c"
PKG_VERSION="3.15.0"
PKG_SHA256="aed133ecf121b0ec454c9d28d34edab41898f56a67dacce09a1a645e84c0edfe"
PKG_LICENSE="GPL"
PKG_SITE="https://github.com/nats-io/nats.c"
PKG_URL="https://github.com/nats-io/nats.c/archive/refs/tags/v${PKG_VERSION}.tar.gz"
PKG_DEPENDS_TARGET="toolchain _libsodium openssl"
PKG_LONGDESC="A C client for NATS"
PKG_BUILD_FLAGS="+speed"

PKG_CMAKE_OPTS_TARGET="-DNATS_BUILD_WITH_TLS=ON \
					   -DNATS_BUILD_USE_SODIUM=ON \
					   -DCMAKE_INSTALL_PREFIX=/usr \
					   -DNATS_BUILD_LIB_STATIC=OFF\
					   -DBUILD_TESTING=OFF \
                      "

pre_configure_target() {
  export LDFLAGS="$(echo ${LDFLAGS} | sed -e "s|-Wl,--as-needed||") -L${SYSROOT_PREFIX}/usr/local/lib"
}
