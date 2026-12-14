// SPDX-License-Identifier: GPL-2.0
/*
 * Built-in build of KernelSU-Next's SUSFS (see Makefile).
 *
 * The hide_syms layer stays unarmed: its kprobes on m_show (/proc/modules) and
 * s_show (/proc/kallsyms) are resolved through the seq_operations table, and on
 * this Samsung 5.10 LLVM-CFI kernel that lands wrong (the first read of
 * /proc/modules panicked with "bad mode" in seq_read_iter). Untrusted apps can't
 * read either file under SELinux anyway.
 */
#define susfs_hide_syms_init neokernel_susfs_hide_syms_off
#define susfs_hide_syms_exit neokernel_susfs_hide_syms_off_exit
#include "../../KernelSU-Next/kernel/susfs/susfs_main.c"
#undef susfs_hide_syms_init
#undef susfs_hide_syms_exit

int neokernel_susfs_hide_syms_off(void)
{
	return 0;
}

void neokernel_susfs_hide_syms_off_exit(void)
{
}
