#!/system/bin/sh
# Clear the bootloop guard once Android has finished booting with the LKM loaded.
MODDIR=${0%/*}
until [ "$(getprop sys.boot_completed)" = 1 ]; do sleep 2; done
sleep 30
rm -f "$MODDIR/.loading"
echo "$(date) boot completed, guard cleared" >> "$MODDIR/last_load.log"
