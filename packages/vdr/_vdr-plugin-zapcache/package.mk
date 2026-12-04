# SPDX-License-Identifier: GPL-2.0-or-later

PKG_NAME="_vdr-plugin-zapcache"
PKG_VERSION="fb696aef19ad4e2f0804f3c65c15dae1d3839fc8"
PKG_SHA256="d528776e585e93b4598e185c8265a84a7a8aee0e5bf7406c962f3c8786692185"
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
