# SPDX-License-Identifier: GPL-2.0-or-later

PKG_NAME="_vdr-plugin-extepg"
PKG_VERSION="2918c0c937274389ac2163b3fb81a1ac4fdd710b"
PKG_SHA256="4539fe8b753777f353c96eebc20f38b8b3eccc98d3676a188d8e247feb9b3362"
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
