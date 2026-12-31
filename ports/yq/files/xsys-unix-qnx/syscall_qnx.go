// Copyright 2026 The Go Authors. All rights reserved.
// Use of this source code is governed by a BSD-style
// license that can be found in the LICENSE file.

// QNX OS 8.0. Go's package syscall for QNX has the error numbers, constants,
// structures and most calls: zalias_qnx.go gives them the names of this
// package. This file adds what package syscall does not have or does not
// export. Every call goes through libc, as on OpenBSD: QNX has no system
// call numbers.

//go:build qnx

package unix

import (
	"syscall"
	"time"
	"unsafe"
)

// Implemented in the runtime package (runtime/syscall_qnx.go).
func syscall_syscall(fn, a1, a2, a3 uintptr) (r1, r2 uintptr, err syscall.Errno)
func syscall_syscall6(fn, a1, a2, a3, a4, a5, a6 uintptr) (r1, r2 uintptr, err syscall.Errno)

//go:linkname syscall_syscall syscall.syscall
//go:linkname syscall_syscall6 syscall.syscall6

// Addresses of the assembly trampolines in asm_qnx.s.
var (
	libc_ioctl_trampoline_addr         uintptr
	libc_fcntl_trampoline_addr         uintptr
	libc_openat_trampoline_addr        uintptr
	libc_unlinkat_trampoline_addr      uintptr
	libc_mkdirat_trampoline_addr       uintptr
	libc_renameat_trampoline_addr      uintptr
	libc_linkat_trampoline_addr        uintptr
	libc_symlinkat_trampoline_addr     uintptr
	libc_readlinkat_trampoline_addr    uintptr
	libc_faccessat_trampoline_addr     uintptr
	libc_fchmodat_trampoline_addr      uintptr
	libc_fchownat_trampoline_addr      uintptr
	libc_fstatat_trampoline_addr       uintptr
	libc_utimensat_trampoline_addr     uintptr
	libc_statvfs_trampoline_addr       uintptr
	libc_fstatvfs_trampoline_addr      uintptr
	libc_select_trampoline_addr        uintptr
	libc_poll_trampoline_addr          uintptr
	libc_mlock_trampoline_addr         uintptr
	libc_munlock_trampoline_addr       uintptr
	libc_msync_trampoline_addr         uintptr
	libc_posix_madvise_trampoline_addr uintptr
	libc_posix_openpt_trampoline_addr  uintptr
	libc_grantpt_trampoline_addr       uintptr
	libc_unlockpt_trampoline_addr      uintptr
	libc_ptsname_r_trampoline_addr     uintptr
)

//go:cgo_import_dynamic libc_ioctl ioctl "libc.so.6"
//go:cgo_import_dynamic libc_fcntl fcntl "libc.so.6"
//go:cgo_import_dynamic libc_openat openat "libc.so.6"
//go:cgo_import_dynamic libc_unlinkat unlinkat "libc.so.6"
//go:cgo_import_dynamic libc_mkdirat mkdirat "libc.so.6"
//go:cgo_import_dynamic libc_renameat renameat "libc.so.6"
//go:cgo_import_dynamic libc_linkat linkat "libc.so.6"
//go:cgo_import_dynamic libc_symlinkat symlinkat "libc.so.6"
//go:cgo_import_dynamic libc_readlinkat readlinkat "libc.so.6"
//go:cgo_import_dynamic libc_faccessat faccessat "libc.so.6"
//go:cgo_import_dynamic libc_fchmodat fchmodat "libc.so.6"
//go:cgo_import_dynamic libc_fchownat fchownat "libc.so.6"
//go:cgo_import_dynamic libc_fstatat fstatat "libc.so.6"
//go:cgo_import_dynamic libc_utimensat utimensat "libc.so.6"
//go:cgo_import_dynamic libc_statvfs statvfs "libc.so.6"
//go:cgo_import_dynamic libc_fstatvfs fstatvfs "libc.so.6"
//go:cgo_import_dynamic libc_select select "libc.so.6"
//go:cgo_import_dynamic libc_poll poll "libc.so.6"
//go:cgo_import_dynamic libc_mlock mlock "libc.so.6"
//go:cgo_import_dynamic libc_munlock munlock "libc.so.6"
//go:cgo_import_dynamic libc_msync msync "libc.so.6"
//go:cgo_import_dynamic libc_posix_madvise posix_madvise "libc.so.6"
//go:cgo_import_dynamic libc_posix_openpt posix_openpt "libc.so.6"
//go:cgo_import_dynamic libc_grantpt grantpt "libc.so.6"
//go:cgo_import_dynamic libc_unlockpt unlockpt "libc.so.6"
//go:cgo_import_dynamic libc_ptsname_r ptsname_r "libc.so.6"

const (
	F_OK = 0x0
	X_OK = 0x1
	W_OK = 0x2
	R_OK = 0x4

	FIONREAD = 0x4004667f

	// <poll.h>
	POLLRDNORM = 0x1
	POLLOUT    = 0x2
	POLLWRNORM = 0x2
	POLLRDBAND = 0x4
	POLLIN     = 0x5
	POLLPRI    = 0x8
	POLLWRBAND = 0x10
	POLLERR    = 0x20
	POLLHUP    = 0x40
	POLLNVAL   = 0x1000

	// Advice for Madvise. QNX has posix_madvise() only: these are the
	// POSIX_MADV_* values.
	MADV_NORMAL     = 0x0
	MADV_SEQUENTIAL = 0x1
	MADV_RANDOM     = 0x2
	MADV_WILLNEED   = 0x3
	MADV_DONTNEED   = 0x4

	FD_SETSIZE = 256
	NFDBITS    = 32
)

type Winsize struct {
	Row    uint16
	Col    uint16
	Xpixel uint16
	Ypixel uint16
}

type PollFd struct {
	Fd      int32
	Events  int16
	Revents int16
}

type Statvfs_t struct {
	Bsize    uint64
	Frsize   uint64
	Blocks   uint64
	Bfree    uint64
	Bavail   uint64
	Files    uint64
	Ffree    uint64
	Favail   uint64
	Fsid     uint64
	Basetype [16]int8
	Flag     uint64
	Namemax  uint64
	Filler   [21]uint32
	_        [4]byte
}

type FdSet struct {
	Bits [FD_SETSIZE / NFDBITS]int32
}

// Set adds fd to the set fds.
func (fds *FdSet) Set(fd int) { fds.Bits[fd/NFDBITS] |= int32(uint32(1) << (uint(fd) % NFDBITS)) }

// Clear removes fd from the set fds.
func (fds *FdSet) Clear(fd int) { fds.Bits[fd/NFDBITS] &^= int32(uint32(1) << (uint(fd) % NFDBITS)) }

// IsSet returns whether fd is in the set fds.
func (fds *FdSet) IsSet(fd int) bool {
	return fds.Bits[fd/NFDBITS]&int32(uint32(1)<<(uint(fd)%NFDBITS)) != 0
}

// Zero clears the set fds.
func (fds *FdSet) Zero() {
	for i := range fds.Bits {
		fds.Bits[i] = 0
	}
}

func errOrNil(e syscall.Errno) error {
	if e != 0 {
		return e
	}
	return nil
}

var zero byte

func bufPtr(b []byte) unsafe.Pointer {
	if len(b) > 0 {
		return unsafe.Pointer(&b[0])
	}
	return unsafe.Pointer(&zero)
}

func ioctlPtr(fd int, req uint, arg unsafe.Pointer) error {
	_, _, e := syscall_syscall(libc_ioctl_trampoline_addr, uintptr(fd), uintptr(req), uintptr(arg))
	return errOrNil(e)
}

// IoctlSetInt performs an ioctl operation which sets an integer value
// on fd, using the specified request number.
func IoctlSetInt(fd int, req uint, value int) error {
	_, _, e := syscall_syscall(libc_ioctl_trampoline_addr, uintptr(fd), uintptr(req), uintptr(value))
	return errOrNil(e)
}

// IoctlSetPointerInt performs an ioctl operation which sets an
// integer value on fd, using the specified request number. The ioctl
// argument is called with a pointer to the integer value, rather than
// passing the integer value directly.
func IoctlSetPointerInt(fd int, req uint, value int) error {
	v := int32(value)
	return ioctlPtr(fd, req, unsafe.Pointer(&v))
}

// IoctlGetInt performs an ioctl operation which gets an integer value
// from fd, using the specified request number.
func IoctlGetInt(fd int, req uint) (int, error) {
	var value int32
	err := ioctlPtr(fd, req, unsafe.Pointer(&value))
	return int(value), err
}

// IoctlSetWinsize performs an ioctl on fd with a *Winsize argument.
func IoctlSetWinsize(fd int, req uint, value *Winsize) error {
	return ioctlPtr(fd, req, unsafe.Pointer(value))
}

// IoctlGetWinsize performs an ioctl on fd that fills a Winsize.
func IoctlGetWinsize(fd int, req uint) (*Winsize, error) {
	var value Winsize
	err := ioctlPtr(fd, req, unsafe.Pointer(&value))
	return &value, err
}

// IoctlSetTermios performs an ioctl on fd with a *Termios.
func IoctlSetTermios(fd int, req uint, value *Termios) error {
	return ioctlPtr(fd, req, unsafe.Pointer(value))
}

// IoctlGetTermios performs an ioctl on fd that fills a Termios.
func IoctlGetTermios(fd int, req uint) (*Termios, error) {
	var value Termios
	err := ioctlPtr(fd, req, unsafe.Pointer(&value))
	return &value, err
}

// FcntlInt performs a fcntl syscall on fd with the provided command and argument.
func FcntlInt(fd uintptr, cmd, arg int) (int, error) {
	r, _, e := syscall_syscall(libc_fcntl_trampoline_addr, fd, uintptr(cmd), uintptr(arg))
	return int(int32(r)), errOrNil(e)
}

// FcntlFlock performs a fcntl syscall for the F_GETLK, F_SETLK or F_SETLKW command.
func FcntlFlock(fd uintptr, cmd int, lk *Flock_t) error {
	_, _, e := syscall_syscall(libc_fcntl_trampoline_addr, fd, uintptr(cmd), uintptr(unsafe.Pointer(lk)))
	return errOrNil(e)
}

func Openat(dirfd int, path string, flags int, mode uint32) (int, error) {
	p, err := syscall.BytePtrFromString(path)
	if err != nil {
		return -1, err
	}
	r, _, e := syscall_syscall6(libc_openat_trampoline_addr, uintptr(dirfd), uintptr(unsafe.Pointer(p)), uintptr(flags), uintptr(mode), 0, 0)
	return int(int32(r)), errOrNil(e)
}

func Unlinkat(dirfd int, path string, flags int) error {
	p, err := syscall.BytePtrFromString(path)
	if err != nil {
		return err
	}
	_, _, e := syscall_syscall(libc_unlinkat_trampoline_addr, uintptr(dirfd), uintptr(unsafe.Pointer(p)), uintptr(flags))
	return errOrNil(e)
}

func Mkdirat(dirfd int, path string, mode uint32) error {
	p, err := syscall.BytePtrFromString(path)
	if err != nil {
		return err
	}
	_, _, e := syscall_syscall(libc_mkdirat_trampoline_addr, uintptr(dirfd), uintptr(unsafe.Pointer(p)), uintptr(mode))
	return errOrNil(e)
}

func Renameat(olddirfd int, oldpath string, newdirfd int, newpath string) error {
	o, err := syscall.BytePtrFromString(oldpath)
	if err != nil {
		return err
	}
	n, err := syscall.BytePtrFromString(newpath)
	if err != nil {
		return err
	}
	_, _, e := syscall_syscall6(libc_renameat_trampoline_addr, uintptr(olddirfd), uintptr(unsafe.Pointer(o)), uintptr(newdirfd), uintptr(unsafe.Pointer(n)), 0, 0)
	return errOrNil(e)
}

func Linkat(olddirfd int, oldpath string, newdirfd int, newpath string, flags int) error {
	o, err := syscall.BytePtrFromString(oldpath)
	if err != nil {
		return err
	}
	n, err := syscall.BytePtrFromString(newpath)
	if err != nil {
		return err
	}
	_, _, e := syscall_syscall6(libc_linkat_trampoline_addr, uintptr(olddirfd), uintptr(unsafe.Pointer(o)), uintptr(newdirfd), uintptr(unsafe.Pointer(n)), uintptr(flags), 0)
	return errOrNil(e)
}

func Symlinkat(oldpath string, newdirfd int, newpath string) error {
	o, err := syscall.BytePtrFromString(oldpath)
	if err != nil {
		return err
	}
	n, err := syscall.BytePtrFromString(newpath)
	if err != nil {
		return err
	}
	_, _, e := syscall_syscall(libc_symlinkat_trampoline_addr, uintptr(unsafe.Pointer(o)), uintptr(newdirfd), uintptr(unsafe.Pointer(n)))
	return errOrNil(e)
}

func Readlinkat(dirfd int, path string, buf []byte) (int, error) {
	p, err := syscall.BytePtrFromString(path)
	if err != nil {
		return -1, err
	}
	r, _, e := syscall_syscall6(libc_readlinkat_trampoline_addr, uintptr(dirfd), uintptr(unsafe.Pointer(p)), uintptr(bufPtr(buf)), uintptr(len(buf)), 0, 0)
	return int(int32(r)), errOrNil(e)
}

func Faccessat(dirfd int, path string, mode uint32, flags int) error {
	p, err := syscall.BytePtrFromString(path)
	if err != nil {
		return err
	}
	_, _, e := syscall_syscall6(libc_faccessat_trampoline_addr, uintptr(dirfd), uintptr(unsafe.Pointer(p)), uintptr(mode), uintptr(flags), 0, 0)
	return errOrNil(e)
}

func Fchmodat(dirfd int, path string, mode uint32, flags int) error {
	p, err := syscall.BytePtrFromString(path)
	if err != nil {
		return err
	}
	_, _, e := syscall_syscall6(libc_fchmodat_trampoline_addr, uintptr(dirfd), uintptr(unsafe.Pointer(p)), uintptr(mode), uintptr(flags), 0, 0)
	return errOrNil(e)
}

func Fchownat(dirfd int, path string, uid int, gid int, flags int) error {
	p, err := syscall.BytePtrFromString(path)
	if err != nil {
		return err
	}
	_, _, e := syscall_syscall6(libc_fchownat_trampoline_addr, uintptr(dirfd), uintptr(unsafe.Pointer(p)), uintptr(uid), uintptr(gid), uintptr(flags), 0)
	return errOrNil(e)
}

func Fstatat(dirfd int, path string, stat *Stat_t, flags int) error {
	p, err := syscall.BytePtrFromString(path)
	if err != nil {
		return err
	}
	_, _, e := syscall_syscall6(libc_fstatat_trampoline_addr, uintptr(dirfd), uintptr(unsafe.Pointer(p)), uintptr(unsafe.Pointer(stat)), uintptr(flags), 0, 0)
	return errOrNil(e)
}

// UtimesNanoAt sets the access and modification times of path, relative to dirfd.
func UtimesNanoAt(dirfd int, path string, ts []Timespec, flags int) error {
	var t unsafe.Pointer
	if ts != nil {
		if len(ts) != 2 {
			return syscall.EINVAL
		}
		t = unsafe.Pointer(&ts[0])
	}
	p, err := syscall.BytePtrFromString(path)
	if err != nil {
		return err
	}
	_, _, e := syscall_syscall6(libc_utimensat_trampoline_addr, uintptr(dirfd), uintptr(unsafe.Pointer(p)), uintptr(t), uintptr(flags), 0, 0)
	return errOrNil(e)
}

func Statvfs(path string, buf *Statvfs_t) error {
	p, err := syscall.BytePtrFromString(path)
	if err != nil {
		return err
	}
	_, _, e := syscall_syscall(libc_statvfs_trampoline_addr, uintptr(unsafe.Pointer(p)), uintptr(unsafe.Pointer(buf)), 0)
	return errOrNil(e)
}

func Fstatvfs(fd int, buf *Statvfs_t) error {
	_, _, e := syscall_syscall(libc_fstatvfs_trampoline_addr, uintptr(fd), uintptr(unsafe.Pointer(buf)), 0)
	return errOrNil(e)
}

func Select(nfd int, r *FdSet, w *FdSet, e *FdSet, timeout *Timeval) (n int, err error) {
	r1, _, en := syscall_syscall6(libc_select_trampoline_addr, uintptr(nfd), uintptr(unsafe.Pointer(r)), uintptr(unsafe.Pointer(w)), uintptr(unsafe.Pointer(e)), uintptr(unsafe.Pointer(timeout)), 0)
	return int(int32(r1)), errOrNil(en)
}

func Poll(fds []PollFd, timeout int) (n int, err error) {
	var p unsafe.Pointer
	if len(fds) > 0 {
		p = unsafe.Pointer(&fds[0])
	}
	r1, _, e := syscall_syscall(libc_poll_trampoline_addr, uintptr(p), uintptr(len(fds)), uintptr(timeout))
	return int(int32(r1)), errOrNil(e)
}

func Mlock(b []byte) error {
	_, _, e := syscall_syscall(libc_mlock_trampoline_addr, uintptr(bufPtr(b)), uintptr(len(b)), 0)
	return errOrNil(e)
}

func Munlock(b []byte) error {
	_, _, e := syscall_syscall(libc_munlock_trampoline_addr, uintptr(bufPtr(b)), uintptr(len(b)), 0)
	return errOrNil(e)
}

func Msync(b []byte, flags int) error {
	_, _, e := syscall_syscall(libc_msync_trampoline_addr, uintptr(bufPtr(b)), uintptr(len(b)), uintptr(flags))
	return errOrNil(e)
}

// Madvise calls posix_madvise(), which returns the error number.
func Madvise(b []byte, advice int) error {
	r1, _, _ := syscall_syscall(libc_posix_madvise_trampoline_addr, uintptr(bufPtr(b)), uintptr(len(b)), uintptr(advice))
	return errOrNil(syscall.Errno(uint32(r1)))
}

// OpenPTY opens a new pseudo terminal: the descriptor of the control side
// and the path of the terminal side.
func OpenPTY() (fd int, name string, err error) {
	r1, _, e := syscall_syscall(libc_posix_openpt_trampoline_addr, uintptr(O_RDWR|O_NOCTTY), 0, 0)
	if e != 0 {
		return -1, "", e
	}
	fd = int(int32(r1))
	syscall.CloseOnExec(fd)
	var buf [256]byte
	for _, fn := range []uintptr{libc_grantpt_trampoline_addr, libc_unlockpt_trampoline_addr} {
		if _, _, e = syscall_syscall(fn, uintptr(fd), 0, 0); e != 0 {
			syscall.Close(fd)
			return -1, "", e
		}
	}
	// ptsname_r returns the error number or -1
	if r1, _, e = syscall_syscall(libc_ptsname_r_trampoline_addr, uintptr(fd), uintptr(unsafe.Pointer(&buf[0])), uintptr(len(buf))); int32(r1) != 0 {
		if e == 0 {
			e = syscall.Errno(uint32(r1))
		}
		syscall.Close(fd)
		return -1, "", e
	}
	return fd, ByteSliceToString(buf[:]), nil
}

// Major returns the major component of a QNX device number.
func Major(dev uint64) uint32 { return uint32((dev >> 10) & 0x3f) }

// Minor returns the minor component of a QNX device number.
func Minor(dev uint64) uint32 { return uint32(dev & 0x3ff) }

// Mkdev returns a QNX device number generated from the given major and minor components.
func Mkdev(major, minor uint32) uint64 { return uint64(major)<<10 | uint64(minor) }

// ByteSliceFromString returns a NUL-terminated slice of bytes that contains
// the text of s. If s contains a NUL byte at any location, it returns (nil, EINVAL).
func ByteSliceFromString(s string) ([]byte, error) { return syscall.ByteSliceFromString(s) }

// BytePtrFromString returns a pointer to a NUL-terminated array of bytes containing the text of s.
func BytePtrFromString(s string) (*byte, error) { return syscall.BytePtrFromString(s) }

// ByteSliceToString returns a string form of the text represented by the slice s, with a
// terminating NUL and any bytes after the NUL removed.
func ByteSliceToString(s []byte) string {
	for i, c := range s {
		if c == 0 {
			return string(s[:i])
		}
	}
	return string(s)
}

// TimeToTimespec converts t into a Timespec.
func TimeToTimespec(t time.Time) (Timespec, error) {
	return Timespec{Sec: t.Unix(), Nsec: int64(t.Nanosecond())}, nil
}

// ErrnoName returns the error's text: package syscall for QNX has no table of names.
func ErrnoName(e syscall.Errno) string { return e.Error() }

// SignalName returns the signal's text.
func SignalName(s syscall.Signal) string { return s.String() }

// Exec calls execve(2), which replaces the calling executable in the process tree.
func Exec(argv0 string, argv []string, envv []string) error { return syscall.Exec(argv0, argv, envv) }
