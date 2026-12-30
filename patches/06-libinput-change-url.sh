#!/bin/bash

set -e

# gitlab.freedesktop.org delivers libinput-1.33.1.tar.bz2 depending on the server either as bzip2
# or as gzip archive, even with the same URL. The content is identical (gzip -dc | bzip2 -c results
# in the expected checksum), so accept both checksums. tar detects the compression itself.
# Other versions are not changed.
GET=scripts/get_archive
BZIP2=3e76b6840a74ad2392cf03bfa16ca21209ed555e1c50c7bc193821c9c209053b
GZIP=53639c9cfb7b7d8f61fa9e8e15b741eae8d224e3b819d7aa9ebfd6efda1fec98

if grep -q "PKG_SHA256=\"${BZIP2}\"" packages/wayland/libinput/package.mk && ! grep -q "${GZIP}" ${GET}; then
  # the expected checksum is also used for the stamp, otherwise the file would be downloaded again
  sed -i "/^ *CALC_SHA256=\$(sha256sum /a\\
      if [ \"\${PKG_SHA256}\" = \"${BZIP2}\" ] \&\& [ \"\${CALC_SHA256}\" = \"${GZIP}\" ]; then\\
        CALC_SHA256=\"\${PKG_SHA256}\"\\
      fi" ${GET}

  # only a workaround for the download, not fatal
  if ! grep -q "${GZIP}" ${GET}; then
    echo "WARNING: $0: ${GET} not changed"
  fi
fi
