# SPDX-License-Identifier: GPL-2.0-or-later

PKG_NAME="_adblock-rust"
PKG_VERSION="0.14.0"
PKG_SHA256="b70eb0955a5e9db7a990c8d39c6344da1cb9f976c158b3b04e555ffd7592bcfc"
PKG_LICENSE="MPL-2.0"
PKG_SITE="https://github.com/brave/adblock-rust"
PKG_URL="https://github.com/brave/adblock-rust/archive/refs/tags/v${PKG_VERSION}.tar.gz"
PKG_SOURCE_DIR="adblock-rust-${PKG_VERSION}"
PKG_DEPENDS_TARGET="toolchain _rust"
PKG_DEPENDS_UNPACK="_rust"
PKG_LONGDESC="Brave's adblock engine (EasyList/uBlock Origin syntax) as a static library with a C interface."
PKG_TOOLCHAIN="manual"

# adblock-rust has only a Rust API. sources/capi is a small wrapper, which exports it as
# C functions: libadblock.a, adblock.h and adblock.pc. After an update of PKG_VERSION copy
# capi into the unpacked source, run "cargo check" there and copy Cargo.lock back.

case "${TARGET_ARCH}" in
  aarch64) RUST_TARGET_TRIPLE="aarch64-unknown-linux-gnu" ;;
  arm)     RUST_TARGET_TRIPLE="armv7-unknown-linux-gnueabihf" ;;
  x86_64)  RUST_TARGET_TRIPLE="x86_64-unknown-linux-gnu" ;;
esac

make_target() {
  . "$(get_build_dir _rust)/cargo/env"

  # rust-toolchain.toml of adblock-rust requests another version, rustup would download it
  export RUSTUP_TOOLCHAIN="$(get_pkg_version _rust)"

  cargo build \
    --manifest-path ${PKG_BUILD}/capi/Cargo.toml \
    --target ${RUST_TARGET_TRIPLE} \
    --release \
    --locked
}

makeinstall_target() {
  # static library: only needed to build other packages, nothing for the image
  mkdir -p ${SYSROOT_PREFIX}/usr/{include,lib/pkgconfig}
  cp ${PKG_BUILD}/.${TARGET_NAME}/${RUST_TARGET_TRIPLE}/release/libadblock_capi.a ${SYSROOT_PREFIX}/usr/lib/libadblock.a
  cp ${PKG_BUILD}/capi/include/adblock.h ${SYSROOT_PREFIX}/usr/include
  sed -e "s|@VERSION@|${PKG_VERSION}|" ${PKG_BUILD}/capi/adblock.pc.in >${SYSROOT_PREFIX}/usr/lib/pkgconfig/adblock.pc
}
