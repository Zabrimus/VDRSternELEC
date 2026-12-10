# SPDX-License-Identifier: GPL-2.0-or-later

PKG_NAME="_vdr-plugin-zapcache"
PKG_VERSION="d0cc5c49cb0e8da105b639601e062788ca3f54c7"
PKG_SHA256="c7abe411f1962ea68c8c83bd0825741ebb129ba05fbbc3a56f2f92c69ed6b1db"
PKG_LICENSE="AGPLv3"
PKG_SITE="https://github.com/rellla/vdr-plugin-zapcache"
PKG_URL="https://github.com/rellla/vdr-plugin-zapcache/archive/${PKG_VERSION}.zip"
PKG_SOURCE_DIR="vdr-plugin-zapcache-${PKG_VERSION}"
PKG_DEPENDS_TARGET="toolchain _vdr vdr-helper"
PKG_DEPENDS_CONFIG="_vdr"
PKG_NEED_UNPACK="$(get_pkg_directory _vdr) $(get_pkg_directory vdr-helper)"
PKG_DEPENDS_UNPACK="vdr-helper"
PKG_LONGDESC="zapcache - tunes the neighbour channels ahead and buffers them for a faster channel switch"
PKG_BUILD_FLAGS="+speed"

pre_make_target() {
  export LDFLAGS="$(echo ${LDFLAGS} | sed -e "s|-Wl,--as-needed||") -L${SYSROOT_PREFIX}/usr/local/lib"
  export PKG_CONFIG_DISABLE_SYSROOT_PREPEND="yes"
  export VDRDIR=$(get_install_dir _vdr)/usr/local/lib/pkgconfig
}

post_makeinstall_target() {
  PLUGIN="$(cat ${PKG_BUILD}/Makefile | grep 'PLUGIN = ' | cut -d ' ' -f 3)"
  $(get_build_dir vdr-helper)/zip_config.sh ${INSTALL} ${PKG_DIR} ${PLUGIN}
}
