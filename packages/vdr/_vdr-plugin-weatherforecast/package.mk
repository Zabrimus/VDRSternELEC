# SPDX-License-Identifier: GPL-2.0-or-later

PKG_NAME="_vdr-plugin-weatherforecast"
PKG_VERSION="b76463b7c0ab992757df03e471428c271fb71312"
PKG_SHA256="51a3ebbe13f50c29685fb1feea56286a924433802b73024a158c58574dec37f5"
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
