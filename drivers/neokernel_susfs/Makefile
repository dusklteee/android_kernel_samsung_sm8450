# SPDX-License-Identifier: GPL-2.0
#
# KernelSU-Next's SUSFS (KernelSU-Next/kernel/susfs) built into the kernel image
# instead of as the susfs_guard_lkm module: every source there is compiled through
# a one-line wrapper in this directory, so the submodule stays untouched.
#
# The composite object keeps the module's name, so its parameters still show up
# under /sys/module/susfs_guard_lkm/ like they do for the LKM.

obj-$(CONFIG_NEOKERNEL_SUSFS) += susfs_guard_lkm.o

susfs_guard_lkm-y := susfs_main.o patch_memory.o symbol_resolver.o lsm_hook.o \
		   susfs_uname.o susfs_kstat.o sus_map.o sus_path.o sus_mount.o \
		   spoof_cmdline.o susfs_open_redirect.o susfs_enable_log.o \
		   susfs_avc_spoof.o susfs_supercall.o susfs_hide_syms.o imports_guard.o \
		   ksu_umount_gate.o susfs_fp_hook_nk.o susfs_opath.o

# Same flags as the LKM's own Makefile. 5.10 still has __flush_dcache_area, and has no
# per-task stack protector guard.
ccflags-y += -DKSU_NEW_DCACHE_FLUSH=0 -fno-stack-protector
ccflags-y += -Wno-strict-prototypes -Wno-int-conversion -Wno-gcc-compat -Wno-missing-prototypes
ccflags-y += -Wno-declaration-after-statement -Wno-unused-function
ccflags-y += -I$(srctree)/fs
# SUSFS's copies of the KernelSU-Next hook helpers, renamed (see susfs_rename.h)
ccflags-y += -include $(srctree)/$(src)/susfs_rename.h

# susfs_fp_hook.c is the one source that needs a change for a built-in, BTI-off
# kernel: it is copied out of the submodule and patched at build time (see fixes/;
# not "patches/", which the kernel's .gitignore drops), so it keeps following
# KernelSU-Next's version. Its quoted includes resolve through the -I below.
ccflags-y += -I$(srctree)/KernelSU-Next/kernel/susfs
SUSFS_SRC := $(srctree)/KernelSU-Next/kernel/susfs
quiet_cmd_susfs_patch = PATCH   $@
      cmd_susfs_patch = cp $(SUSFS_SRC)/susfs_fp_hook.c $@ && \
			patch -s --no-backup-if-mismatch $@ < $(srctree)/$(src)/fixes/susfs_fp_hook-bti-off.patch
$(obj)/susfs_fp_hook_nk.c: $(SUSFS_SRC)/susfs_fp_hook.c $(srctree)/$(src)/fixes/susfs_fp_hook-bti-off.patch FORCE
	$(call if_changed,susfs_patch)
targets += susfs_fp_hook_nk.c
