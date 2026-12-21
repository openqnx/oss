#!/bin/bash
# setup.sh [<SDP root>] -- after unpacking gnat-qnx-*.tar.xz: point the binutils links and
# each target's sysroot at the local QNX SDP 8.0 (default $QNX_SDP_ROOT).
set -e
D=$(cd "$(dirname "$0")" && pwd); SDP=${1:-${QNX_SDP_ROOT:?give the SDP root}}
[ -d "$SDP/target/qnx" ] || { echo "no QNX SDP at $SDP"; exit 1; }
for T in aarch64-unknown-nto-qnx8.0.0 x86_64-pc-nto-qnx8.0.0; do
  [ -d "$D/$T" ] || continue
  for t in as ld ld.bfd ar nm ranlib objdump objcopy strip readelf; do
    ln -sfn "$SDP/host/linux/x86_64/usr/bin/$T-$t" "$D/bin/$T-$t"
    ln -sfn "$SDP/host/linux/x86_64/usr/bin/$T-$t" "$D/$T/bin/$t"
  done
  ln -sfn "$SDP/target/qnx" "$D/$T/sysroot"
done
echo "export PATH=$D/bin:\$PATH"
