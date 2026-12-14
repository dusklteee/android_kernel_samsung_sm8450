#!/system/bin/sh
# Load the SUSFS guard LKM that was built against this exact NeoKernel build.
# The module patches kernel internals, so it is only loaded when the running kernel
# release matches the one it was compiled for.
#
# Bootloop guard: .loading is created before insmod and removed by service.sh once the
# boot completes. If it is still there, the previous boot died after the load, so this
# boot skips it; delete .loading (or reinstall) to try again.
MODDIR=${0%/*}
LOG=$MODDIR/last_load.log
want=$(cat "$MODDIR/kernel_release")
have=$(uname -r)
{
    echo "$(date) want=$want have=$have"
    # Checked first: ksud runs this script twice per boot (the post-fs-data.d stub, then
    # the module's own post-fs-data.sh), and the second run must not read the first
    # run's .loading as a boot that died after loading.
    if [ -d /sys/module/susfs_guard_lkm ]; then
        echo "already loaded"
    elif [ -f "$MODDIR/.loading" ]; then
        echo "previous boot did not complete after loading - skipping (rm $MODDIR/.loading to retry)"
        mv "$MODDIR/.loading" "$MODDIR/.load_failed"
    elif [ -f "$MODDIR/.load_failed" ]; then
        echo "load disabled after a failed boot (rm $MODDIR/.load_failed to retry)"
    elif [ "$want" != "$have" ]; then
        echo "kernel mismatch, not loading"
    else
        touch "$MODDIR/.loading"; sync
        /data/adb/ksud insmod "$MODDIR/susfs_guard_lkm.ko"
        echo "insmod rc=$?"
    fi
} >> "$LOG" 2>&1
