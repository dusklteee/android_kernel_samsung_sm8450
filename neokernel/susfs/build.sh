#!/usr/bin/env bash
# Build KernelSU-Next's SUSFS guard LKM against the NeoKernel build tree, so its
# structure layouts match this kernel instead of generic GKI, and package the
# KernelSU module that loads it at boot.
#
# Run after neokernel/build.sh, with the same CLANG/KBT/OUT.
set -euo pipefail

NK=$(cd "$(dirname "$0")/.." && pwd)
SRC=$(dirname "$NK")
OUT=${OUT:-$SRC/../out}
DIST=$OUT/dist
: "${CLANG:?set CLANG to the clang-r416183b bin directory}"
export PATH="$CLANG:$PATH"
HOST_ARGS=()
[ -n "${KBT:-}" ] && HOST_ARGS=(HOSTCFLAGS="-I$KBT/include" HOSTLDFLAGS="-L$KBT/lib64 -Wl,-rpath,$KBT/lib64")

W=$OUT/susfs-lkm
rm -rf "$W" && cp -r "$SRC/KernelSU-Next/kernel/susfs" "$W"
for p in "$NK"/susfs/patches/*.patch; do echo "== patch: $(basename "$p")"; patch -d "$W" -p1 < "$p"; done

# KBUILD_MODPOST_WARN: the LKM imports a few unexported symbols that ksud's insmod
# resolves through kallsyms. The module keeps BTI landing pads of its own, otherwise
# the stat/getdents hooks refuse to install.
make -C "$OUT" M="$W" ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE=aarch64-linux-gnu- \
     "${HOST_ARGS[@]}" KBUILD_MODPOST_WARN=1 \
     KCFLAGS="-mbranch-protection=pac-ret+leaf+bti" -j"$(nproc)" modules
llvm-strip --strip-debug "$W/susfs_guard_lkm.ko"

# KernelSU module: loads the LKM only on the exact kernel it was built for
rel=$(cat "$OUT/include/config/kernel.release")
ver=${rel#*-NeoKernel-}; ver=${ver%-SuSFS}
M=$OUT/neokernel_susfs
rm -rf "$M" && cp -r "$NK/susfs/loader" "$M"
cp "$W/susfs_guard_lkm.ko" "$M/"
echo "$rel" > "$M/kernel_release"
cat > "$M/module.prop" <<PROP
id=neokernel_susfs
name=NeoKernel SuSFS loader
version=$ver
versionCode=$(date +%Y%m%d)
author=dusklte
description=Loads the SuSFS LKM built for NeoKernel ($rel) at boot. Does nothing on any other kernel.
PROP
rm -f "$DIST/NeoKernel-S22-SuSFS-$ver.zip"
(cd "$M" && zip -qr "$DIST/NeoKernel-S22-SuSFS-$ver.zip" .)
modinfo "$W/susfs_guard_lkm.ko" | grep -E "vermagic|name"
ls -la "$DIST"
