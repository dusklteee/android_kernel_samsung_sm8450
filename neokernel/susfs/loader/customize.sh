# Run the loader from post-fs-data.d: ksud executes those common scripts before any
# module's post-fs-data.sh (whose order is not defined), so the SUSFS LKM is already in
# the kernel when other SUSFS modules (susfs4ksu) query it.
mkdir -p /data/adb/post-fs-data.d
cat > /data/adb/post-fs-data.d/00-neokernel-susfs.sh <<'STUB'
#!/system/bin/sh
M=/data/adb/modules/neokernel_susfs
{ [ -f "$M/disable" ] || [ -f "$M/remove" ]; } && exit 0
[ -f "$M/post-fs-data.sh" ] && sh "$M/post-fs-data.sh"
STUB
chmod 755 /data/adb/post-fs-data.d/00-neokernel-susfs.sh
ui_print "- SUSFS loader installed in post-fs-data.d"
