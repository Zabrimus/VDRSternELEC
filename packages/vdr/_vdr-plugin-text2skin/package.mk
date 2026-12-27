# SPDX-License-Identifier: GPL-2.0-or-later

PKG_NAME="_vdr-plugin-text2skin"
PKG_VERSION="9f09240be7fc5267d33c495147725b1c746ebe87"
PKG_SHA256="31d9ab5dfd54e3cc375179ac49a660c71c955f8398416829195ace757e062e20"
PKG_LICENSE="GPL2"
PKG_SITE="https://github.com/unf/vdr-plugin-text2skin"
PKG_URL="https://github.com/unf/vdr-plugin-text2skin/archive/${PKG_VERSION}.zip"
PKG_SOURCE_DIR="vdr-plugin-text2skin-${PKG_VERSION}"
PKG_DEPENDS_TARGET="toolchain _vdr _graphicsmagick vdr-helper"
PKG_DEPENDS_CONFIG="_vdr _graphicsmagick"
PKG_NEED_UNPACK="$(get_pkg_directory _vdr) $(get_pkg_directory vdr-helper)"
PKG_DEPENDS_UNPACK="vdr-helper"
PKG_LONGDESC="VDR text2skin plugin – maintained fork with true colour OSD and VDR 2.8 support."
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
