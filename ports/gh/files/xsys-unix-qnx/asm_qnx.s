// Copyright 2026 The Go Authors. All rights reserved.
// Use of this source code is governed by a BSD-style
// license that can be found in the LICENSE file.

//go:build gc && qnx

#include "textflag.h"

TEXT libc_ioctl_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_ioctl(SB)
GLOBL	·libc_ioctl_trampoline_addr(SB), RODATA, $8
DATA	·libc_ioctl_trampoline_addr(SB)/8, $libc_ioctl_trampoline<>(SB)

TEXT libc_fcntl_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_fcntl(SB)
GLOBL	·libc_fcntl_trampoline_addr(SB), RODATA, $8
DATA	·libc_fcntl_trampoline_addr(SB)/8, $libc_fcntl_trampoline<>(SB)

TEXT libc_openat_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_openat(SB)
GLOBL	·libc_openat_trampoline_addr(SB), RODATA, $8
DATA	·libc_openat_trampoline_addr(SB)/8, $libc_openat_trampoline<>(SB)

TEXT libc_unlinkat_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_unlinkat(SB)
GLOBL	·libc_unlinkat_trampoline_addr(SB), RODATA, $8
DATA	·libc_unlinkat_trampoline_addr(SB)/8, $libc_unlinkat_trampoline<>(SB)

TEXT libc_mkdirat_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_mkdirat(SB)
GLOBL	·libc_mkdirat_trampoline_addr(SB), RODATA, $8
DATA	·libc_mkdirat_trampoline_addr(SB)/8, $libc_mkdirat_trampoline<>(SB)

TEXT libc_renameat_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_renameat(SB)
GLOBL	·libc_renameat_trampoline_addr(SB), RODATA, $8
DATA	·libc_renameat_trampoline_addr(SB)/8, $libc_renameat_trampoline<>(SB)

TEXT libc_linkat_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_linkat(SB)
GLOBL	·libc_linkat_trampoline_addr(SB), RODATA, $8
DATA	·libc_linkat_trampoline_addr(SB)/8, $libc_linkat_trampoline<>(SB)

TEXT libc_symlinkat_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_symlinkat(SB)
GLOBL	·libc_symlinkat_trampoline_addr(SB), RODATA, $8
DATA	·libc_symlinkat_trampoline_addr(SB)/8, $libc_symlinkat_trampoline<>(SB)

TEXT libc_readlinkat_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_readlinkat(SB)
GLOBL	·libc_readlinkat_trampoline_addr(SB), RODATA, $8
DATA	·libc_readlinkat_trampoline_addr(SB)/8, $libc_readlinkat_trampoline<>(SB)

TEXT libc_faccessat_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_faccessat(SB)
GLOBL	·libc_faccessat_trampoline_addr(SB), RODATA, $8
DATA	·libc_faccessat_trampoline_addr(SB)/8, $libc_faccessat_trampoline<>(SB)

TEXT libc_fchmodat_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_fchmodat(SB)
GLOBL	·libc_fchmodat_trampoline_addr(SB), RODATA, $8
DATA	·libc_fchmodat_trampoline_addr(SB)/8, $libc_fchmodat_trampoline<>(SB)

TEXT libc_fchownat_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_fchownat(SB)
GLOBL	·libc_fchownat_trampoline_addr(SB), RODATA, $8
DATA	·libc_fchownat_trampoline_addr(SB)/8, $libc_fchownat_trampoline<>(SB)

TEXT libc_fstatat_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_fstatat(SB)
GLOBL	·libc_fstatat_trampoline_addr(SB), RODATA, $8
DATA	·libc_fstatat_trampoline_addr(SB)/8, $libc_fstatat_trampoline<>(SB)

TEXT libc_utimensat_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_utimensat(SB)
GLOBL	·libc_utimensat_trampoline_addr(SB), RODATA, $8
DATA	·libc_utimensat_trampoline_addr(SB)/8, $libc_utimensat_trampoline<>(SB)

TEXT libc_statvfs_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_statvfs(SB)
GLOBL	·libc_statvfs_trampoline_addr(SB), RODATA, $8
DATA	·libc_statvfs_trampoline_addr(SB)/8, $libc_statvfs_trampoline<>(SB)

TEXT libc_fstatvfs_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_fstatvfs(SB)
GLOBL	·libc_fstatvfs_trampoline_addr(SB), RODATA, $8
DATA	·libc_fstatvfs_trampoline_addr(SB)/8, $libc_fstatvfs_trampoline<>(SB)

TEXT libc_select_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_select(SB)
GLOBL	·libc_select_trampoline_addr(SB), RODATA, $8
DATA	·libc_select_trampoline_addr(SB)/8, $libc_select_trampoline<>(SB)

TEXT libc_poll_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_poll(SB)
GLOBL	·libc_poll_trampoline_addr(SB), RODATA, $8
DATA	·libc_poll_trampoline_addr(SB)/8, $libc_poll_trampoline<>(SB)

TEXT libc_mlock_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_mlock(SB)
GLOBL	·libc_mlock_trampoline_addr(SB), RODATA, $8
DATA	·libc_mlock_trampoline_addr(SB)/8, $libc_mlock_trampoline<>(SB)

TEXT libc_munlock_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_munlock(SB)
GLOBL	·libc_munlock_trampoline_addr(SB), RODATA, $8
DATA	·libc_munlock_trampoline_addr(SB)/8, $libc_munlock_trampoline<>(SB)

TEXT libc_msync_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_msync(SB)
GLOBL	·libc_msync_trampoline_addr(SB), RODATA, $8
DATA	·libc_msync_trampoline_addr(SB)/8, $libc_msync_trampoline<>(SB)

TEXT libc_posix_madvise_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_posix_madvise(SB)
GLOBL	·libc_posix_madvise_trampoline_addr(SB), RODATA, $8
DATA	·libc_posix_madvise_trampoline_addr(SB)/8, $libc_posix_madvise_trampoline<>(SB)

TEXT libc_posix_openpt_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_posix_openpt(SB)
GLOBL	·libc_posix_openpt_trampoline_addr(SB), RODATA, $8
DATA	·libc_posix_openpt_trampoline_addr(SB)/8, $libc_posix_openpt_trampoline<>(SB)

TEXT libc_grantpt_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_grantpt(SB)
GLOBL	·libc_grantpt_trampoline_addr(SB), RODATA, $8
DATA	·libc_grantpt_trampoline_addr(SB)/8, $libc_grantpt_trampoline<>(SB)

TEXT libc_unlockpt_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_unlockpt(SB)
GLOBL	·libc_unlockpt_trampoline_addr(SB), RODATA, $8
DATA	·libc_unlockpt_trampoline_addr(SB)/8, $libc_unlockpt_trampoline<>(SB)

TEXT libc_ptsname_r_trampoline<>(SB),NOSPLIT,$0-0
	JMP	libc_ptsname_r(SB)
GLOBL	·libc_ptsname_r_trampoline_addr(SB), RODATA, $8
DATA	·libc_ptsname_r_trampoline_addr(SB)/8, $libc_ptsname_r_trampoline<>(SB)
