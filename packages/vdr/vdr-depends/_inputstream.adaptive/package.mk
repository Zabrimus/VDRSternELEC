# SPDX-License-Identifier: GPL-2.0
# Copyright (C) 2016-present Team LibreELEC (https://libreelec.tv)

PKG_NAME="_inputstream.adaptive"
PKG_VERSION="21.5.26-Omega"
PKG_SHA256="c6fca33834d6bbba70766a0a1795cf75a6e6e3a1836e67a0bbae721df3de617e"
PKG_REV="1"
PKG_ARCH="any"
PKG_LICENSE="GPL"
PKG_SITE="https://github.com/xbmc/inputstream.adaptive"
PKG_URL="https://github.com/xbmc/inputstream.adaptive/archive/refs/tags/${PKG_VERSION}.tar.gz"
PKG_DEPENDS_TARGET="toolchain kodi-platform bento4 expat"
PKG_SECTION=""
PKG_SHORTDESC="inputstream.adaptive"
PKG_LONGDESC="inputstream.adaptive"

PKG_CMAKE_OPTS_TARGET="-DENABLE_INTERNAL_BENTO4=true"

if [ "${TARGET_ARCH}" = "x86_64" ] || [ "${TARGET_ARCH}" = "arm" ]; then
  PKG_DEPENDS_TARGET+=" nss"
fi

pre_configure_target() {
	mkdir -p ${PKG_BUILD}/include
	cp -a ${PKG_DIR}/includes/* ${PKG_BUILD}/include
}
