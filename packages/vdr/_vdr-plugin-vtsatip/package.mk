# SPDX-License-Identifier: GPL-2.0-or-later

PKG_NAME="_vdr-plugin-vtsatip"
PKG_VERSION="2fdd6a62050b54d27869aeab0d4d0ae3c27cfdd5"
PKG_SHA256="7a72bb0591113eb20eaf91487a6d7fe1a84fa0d6f670819bc39bbe045f3b4af5"
PKG_LICENSE="GPL"
PKG_SITE="https://github.com/rellla/vdr-plugin-vtsatip"
PKG_URL="https://github.com/rellla/vdr-plugin-vtsatip/archive/${PKG_VERSION}.zip"
PKG_SOURCE_DIR="vdr-plugin-vtsatip-${PKG_VERSION}"
PKG_DEPENDS_TARGET="toolchain _vdr vdr-helper"
PKG_DEPENDS_CONFIG="_vdr"
PKG_NEED_UNPACK="$(get_pkg_directory _vdr) $(get_pkg_directory vdr-helper)"
PKG_DEPENDS_UNPACK="vdr-helper"
PKG_LONGDESC="vtsatip - SAT>IP plugin for VDR with the behaviour of vtuner-ng"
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
