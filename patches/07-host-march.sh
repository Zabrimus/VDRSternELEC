#!/bin/bash

set -e

# The build tools for the host are compiled with -march=native. On some ARM servers (e.g. the
# runners of GitHub) gcc then uses instructions which the assembler rejects:
#   Error: selected processor does not support `eor3 v0.16b,v0.16b,v1.16b,v3.16b'
# Use the generic armv8-a on aarch64 hosts. Other hosts and the image itself are not changed.
sed -i 's#-march=native#-march=$([ "$(uname -m)" = "aarch64" ] \&\& echo armv8-a || echo native)#' config/optimize

if ! grep -q 'echo armv8-a' config/optimize; then
  echo "WARNING: $0: -march=native not found in config/optimize"
fi
