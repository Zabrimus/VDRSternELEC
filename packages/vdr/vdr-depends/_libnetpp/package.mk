# SPDX-License-Identifier: GPL-2.0-or-later

PKG_NAME="_libnetpp"
PKG_VERSION="c1134cc736dee7ab7b28fe945606fb8802563762"
PKG_SHA256="f1c76ff5cbf952b5ee643a974592b71783e48443e2d52f6eb609fa1620e1ee8f"
PKG_LICENSE="GPL2"
PKG_SITE="https://github.com/jowi24/libnetpp"
PKG_URL="https://github.com/jowi24/libnetpp/archive/${PKG_VERSION}.zip"
PKG_SOURCE_DIR="libnetpp-${PKG_VERSION}"
PKG_DEPENDS_TARGET="toolchain _liblogpp boost"
PKG_DEPENDS_UNPACK="_liblogpp _libconvpp"
PKG_LONGDESC="TODO"
PKG_TOOLCHAIN="manual"
PKG_BUILD_FLAGS="+speed"

pre_configure_target() {
  export LDFLAGS="$(echo ${LDFLAGS} | sed -e "s|-Wl,--as-needed||") -L${SYSROOT_PREFIX}/usr/local/lib"
}

make_target() {
  LOGPP=$(get_build_dir _liblogpp)
  CONVPP=$(get_build_dir _libconvpp)

  cd ..
  make CXXFLAGS="-I${LOGPP} -I${CONVPP} -fPIC"
}

post_make_target() {
	# reorganize build folder
	DIR=$(get_build_dir _libnetpp)
	mkdir ${DIR}/libnet++
	cp *.h ${DIR}/libnet++
	ln -s _libnetpp*.a libnet++.a
}
