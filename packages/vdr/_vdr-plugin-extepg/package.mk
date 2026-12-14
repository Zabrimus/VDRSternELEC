# SPDX-License-Identifier: GPL-2.0-or-later

PKG_NAME="_vdr-plugin-extepg"
PKG_VERSION="5378d22f334136bbd8a85bd28a78af116f8f848a"
PKG_SHA256="6bd6d96850f8aa65e436b5f808f86649505ef70f73cf456a8aab51d94bf66d08"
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
