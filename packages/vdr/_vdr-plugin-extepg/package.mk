# SPDX-License-Identifier: GPL-2.0-or-later

PKG_NAME="_vdr-plugin-extepg"
PKG_VERSION="ad835741b36d3f695ae2a244768979c28da51a8e"
PKG_SHA256="27d45f73900810b0d9e2dbc59ab776149923cba4888cd5ddd8d5e9d9d8678d76"
PKG_LICENSE="GPL"
PKG_SITE="https://github.com/Zabrimus/vdr-plugin-extepg"
PKG_URL="https://github.com/Zabrimus/vdr-plugin-extepg/archive/${PKG_VERSION}.zip"
PKG_SOURCE_DIR="vdr-plugin-extepg-${PKG_VERSION}"
PKG_DEPENDS_TARGET="toolchain _vdr vdr-helper"
PKG_DEPENDS_CONFIG="_vdr"
PKG_NEED_UNPACK="$(get_pkg_directory _vdr) $(get_pkg_directory vdr-helper)"
PKG_DEPENDS_UNPACK="vdr-helper"
PKG_LONGDESC="extepg is a VDR plugin that connects VDR to an external EPG server over HTTP."
PKG_BUILD_FLAGS="+speed"
PKG_TOOLCHAIN="make"

pre_make_target() {
  export LDFLAGS="$(echo ${LDFLAGS} | sed -e "s|-Wl,--as-needed||") -L${SYSROOT_PREFIX}/usr/local/lib"
  export PKG_CONFIG_DISABLE_SYSROOT_PREPEND="yes"
  export VDRDIR=$(get_install_dir _vdr)/usr/local/lib/pkgconfig
}

post_makeinstall_target() {
  PLUGIN="$(cat ${PKG_BUILD}/Makefile | grep 'PLUGIN = ' | cut -d ' ' -f 3)"
  $(get_build_dir vdr-helper)/zip_config.sh ${INSTALL} ${PKG_DIR} ${PLUGIN}
}
