#!/bin/bash

set -e

# gitlab.freedesktop.org delivers libinput-1.33.1.tar.bz2 compressed with gzip, so the checksum
# is wrong. Use the tar.gz with the same content. Other versions are not changed.
PKG=packages/wayland/libinput/package.mk

if grep -q 'PKG_SHA256="3e76b6840a74ad2392cf03bfa16ca21209ed555e1c50c7bc193821c9c209053b"' ${PKG}; then
  sed -i -e '/^PKG_URL=/s#\.tar\.bz2"#.tar.gz"#' \
         -e 's#^PKG_SHA256=.*#PKG_SHA256="53639c9cfb7b7d8f61fa9e8e15b741eae8d224e3b819d7aa9ebfd6efda1fec98"#' ${PKG}

  # only a workaround for the download, not fatal
  if ! grep -q '^PKG_URL=.*\.tar\.gz"' ${PKG}; then
    echo "WARNING: $0: URL of libinput not changed"
  fi
fi
