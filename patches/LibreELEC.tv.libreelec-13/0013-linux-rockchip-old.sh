#!/bin/bash

set -e

# RK3288, RK3328 and RK3399 use the kernel 7.4 with the patches of rockchip-old, but some of
# them are made for an older kernel and can't be applied. rockchip-old-7.4 contains the ported
# patches. Only the known old versions are replaced, so this does nothing if LibreELEC
# changes or removes them.
SRC="$(cd "$(dirname "$0")" && pwd)/rockchip-old-7.4"
DEST=packages/linux/patches/rockchip-old

if [ ! -d ${DEST} ]; then
  echo "${DEST} doesn't exist anymore, nothing to do"
  exit 0
fi

# all or nothing, the patches depend on each other
if ! (cd ${DEST} && sha256sum --quiet -c -) << 'EOF'
61da98ea7fe232544045debc866a275990c2d62005735ffde3377652c63248af  rockchip-0004-WIP-1000-drm-rockchip-dw-hdmi-encoder-error-handling.patch
87008936d0e1cb52993f1f234e01773a55614b628cbe8dd58a66c84d18cb93ed  rockchip-0012-WIP-1000-drm-rockchip-dw-hdmi-add-bridge-and-switch-.patch
68c2a5eb9ec1bb0a4413c8da6617fbf44b381848eb444a046cf84c0426e6f51c  rockchip-0020-WIP-1000-drm-rockchip-dw_hdmi-add-10-bit-rgb-bus-for.patch
4fc66d4e72330e84b7b210b0d23d1e179eaa70a5e05c45dfe1cd5beedd8be695  rockchip-0022-WIP-1000-drm-rockchip-add-yuv444-support.patch
be79f0e1cb8ff854b6c1ab70d875b338ebaeb02ead6d802992f42356e1abfeec  rockchip-0023-WIP-1000-drm-rockchip-add-yuv420-support.patch
28da83ebebbc9426676a6cad674429e7c755a125a2dc46f1571ea5f23417ca33  rockchip-0038-WIP-1002-ARM-arm64-dts-rockchip-align-sound-card-nam.patch
67b155ec95b5ce7b1088692baf0832215a6e25595103750f432b1e5128e80003  rockchip-0062-drm-rockchip-dw-hdmi-allocate-the-bridge-with-devm-d.patch
EOF
then
  echo "WARNING: $0: patches in ${DEST} have been changed, they are not replaced"
  exit 0
fi

cp "${SRC}"/*.patch ${DEST}

# 0004: part of 7.4, 0062: included in the ported patch 0012
rm ${DEST}/rockchip-0004-*.patch ${DEST}/rockchip-0062-*.patch
