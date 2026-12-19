# SPDX-License-Identifier: GPL-2.0-or-later

PKG_NAME="_vdr-plugin-weatherforecast"
PKG_VERSION="2976a4b99fef8f577127f08e82e05dde1383917f"
PKG_SHA256="77e09c8c1b3259c929412bac24cac63e2d4e524c0c1cf8b63a5de3e92dd39675"
PKG_LICENSE="GPL"
PKG_SITE="https://github.com/horchi/vdr-plugin-weatherforecast"
PKG_URL="https://github.com/horchi/vdr-plugin-weatherforecast/archive/${PKG_VERSION}.zip"
PKG_SOURCE_DIR="vdr-plugin-weatherforecast-${PKG_VERSION}"
PKG_DEPENDS_TARGET="toolchain _vdr _vdr-plugin-skindesigner vdr-helper"
PKG_DEPENDS_CONFIG="_vdr _vdr-plugin-skindesigner"
PKG_NEED_UNPACK="$(get_pkg_directory _vdr) $(get_pkg_directory vdr-helper)"
PKG_DEPENDS_UNPACK="vdr-helper"
PKG_LONGDESC="TODO"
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
