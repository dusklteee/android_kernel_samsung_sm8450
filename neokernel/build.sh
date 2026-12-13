#!/usr/bin/env bash
# Build the NeoKernel GKI Image for the Galaxy S22 (r0q, SM8450).
#
# Only the boot Image is shipped, so this builds this tree (the GKI "common" kernel)
# directly with make instead of going through Qualcomm's prepare_vendor.sh, which also
# builds the whole msm-kernel just to produce vendor modules that stay stock.
#
# The config is ZeroX v1.1's (base.config, taken from the running kernel) plus the
# fragments in fragments/, applied in name order.
#
# Usage:
#   CLANG=/path/to/clang-r416183b/bin [KBT=/path/to/kernel-build-tools/linux-x86] \
#   [OUT=../out] [LOCALVERSION_STR=-NeoKernel-x] neokernel/build.sh [clean]
#
#   CLANG  Samsung/AOSP clang 12 (r416183b), the compiler ZeroX v1.1 was built with.
#   KBT    optional: AOSP kernel-build-tools prebuilt. Its BoringSSL is needed when the
#          host OpenSSL has no ENGINE API (OpenSSL 4.x), which 5.10's sign-file uses.
set -euo pipefail

NK=$(cd "$(dirname "$0")" && pwd)
SRC=$(dirname "$NK")
OUT=${OUT:-$SRC/../out}
DIST=$OUT/dist
: "${CLANG:?set CLANG to the clang-r416183b bin directory}"
export PATH="$CLANG:$PATH"

HOST_ARGS=()
if [ -n "${KBT:-}" ]; then
    HOST_ARGS=(HOSTCFLAGS="-I$KBT/include" HOSTLDFLAGS="-L$KBT/lib64 -Wl,-rpath,$KBT/lib64")
fi

MAKE_ARGS=(-C "$SRC" O="$OUT" ARCH=arm64 LLVM=1 LLVM_IAS=1
           CROSS_COMPILE=aarch64-linux-gnu- CROSS_COMPILE_COMPAT=arm-linux-gnueabi-
           CLANG_TRIPLE=aarch64-linux-gnu-
           KBUILD_BUILD_USER=dusklte KBUILD_BUILD_HOST=neokernel
           LOCALVERSION= "${HOST_ARGS[@]}" -j"$(nproc)")

[ "${1:-}" = clean ] && rm -rf "$OUT"
mkdir -p "$OUT" "$DIST"
echo "== clang: $(clang --version | head -1)"

# 1) KMI symbol list, built the way the GKI build does it (TRIM_NONLISTED_KMI=1)
(
    cd "$SRC"
    KMI_SYMBOL_LIST= ADDITIONAL_KMI_SYMBOL_LISTS=
    eval "$(grep -A60 '^KMI_SYMBOL_LIST=' build.config.gki.aarch64 | sed '/^"$/q')"
    # a blank line between lists, since some of them lack a final newline
    for l in $KMI_SYMBOL_LIST $ADDITIONAL_KMI_SYMBOL_LISTS; do cat "$l"; echo; done |
        "$NK/tools/flatten_symbol_list" > "$OUT/abi_symbollist.raw"
    if grep -q '\[' "$OUT/abi_symbollist.raw"; then echo "broken KMI list" >&2; exit 1; fi
)
echo "== KMI symbols whitelisted: $(wc -l < "$OUT/abi_symbollist.raw")"

# 2) Config: ZeroX v1.1 config + our fragments
cp "$NK/base.config" "$OUT/.config"
"$SRC/scripts/config" --file "$OUT/.config" \
    --set-str UNUSED_KSYMS_WHITELIST "$OUT/abi_symbollist.raw"
for f in "$NK"/fragments/*.config; do
    echo "== fragment: $(basename "$f")"
    "$SRC/scripts/kconfig/merge_config.sh" -m -O "$OUT" "$OUT/.config" "$f" >/dev/null
done
if [ -n "${LOCALVERSION_STR:-}" ]; then
    "$SRC/scripts/config" --file "$OUT/.config" --set-str LOCALVERSION "$LOCALVERSION_STR"
fi
make "${MAKE_ARGS[@]}" olddefconfig

# 3) Build
time make "${MAKE_ARGS[@]}" Image modules

cp "$OUT/arch/arm64/boot/Image" "$OUT/Module.symvers" "$DIST/"
cp "$OUT/.config" "$DIST/config"
echo "== DONE: $(cat "$OUT/include/config/kernel.release")"
