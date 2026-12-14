/* SPDX-License-Identifier: GPL-2.0 */
/*
 * Forced into every SUSFS translation unit (see Makefile).
 *
 * SUSFS carries its own copies of KernelSU-Next's hook helpers (patch_memory,
 * symbol_resolver, lsm_hook) under the same global names. As a module it had its
 * own symbol namespace; built into the image next to KernelSU-Next they clash at
 * link time, so SUSFS's copies get a prefix here.
 */
#ifndef _NEOKERNEL_SUSFS_RENAME_H
#define _NEOKERNEL_SUSFS_RENAME_H

#define find_kernel_symbol_exact                 neosusfs_find_kernel_symbol_exact
#define ksu_init_symbol_resolver                 neosusfs_ksu_init_symbol_resolver
#define ksu_lsm_hook                             neosusfs_ksu_lsm_hook
#define ksu_lsm_hook_exit                        neosusfs_ksu_lsm_hook_exit
#define ksu_lsm_hook_init                        neosusfs_ksu_lsm_hook_init
#define ksu_lsm_unhook                           neosusfs_ksu_lsm_unhook
#define ksu_patch_text                           neosusfs_ksu_patch_text
#define ksu_register_lsm_hook                    neosusfs_ksu_register_lsm_hook
#define ksu_resolve_symbol_for_functable_hook    neosusfs_ksu_resolve_symbol_for_functable_hook
#define ksu_unregister_lsm_hook                  neosusfs_ksu_unregister_lsm_hook
#define phys_from_virt                           neosusfs_phys_from_virt
#define scan_call_to                             neosusfs_scan_call_to

#endif
