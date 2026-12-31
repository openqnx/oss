package pty

import (
	"os"
	"syscall"
	"unsafe"

	"golang.org/x/sys/unix"
)

// QNX has no system call numbers: the ioctls and the pseudo terminals go
// through libc.

const (
	TIOCGWINSZ = unix.TIOCGWINSZ
	TIOCSWINSZ = unix.TIOCSWINSZ
)

func open() (pty, tty *os.File, err error) {
	fd, name, err := unix.OpenPTY()
	if err != nil {
		return nil, nil, os.NewSyscallError("posix_openpt", err)
	}
	p := os.NewFile(uintptr(fd), "pty")
	t, err := os.OpenFile(name, os.O_RDWR|syscall.O_NOCTTY, 0) //nolint:gosec // Expected Open from a variable.
	if err != nil {
		_ = p.Close() // Best effort.
		return nil, nil, err
	}
	return p, t, nil
}

func ioctlInner(fd, cmd, ptr uintptr) error {
	// Only the two window size requests are used on QNX.
	ws := (*unix.Winsize)(unsafe.Pointer(ptr)) //nolint:govet // The callers keep it alive.
	switch cmd {
	case TIOCSWINSZ:
		return unix.IoctlSetWinsize(int(fd), uint(cmd), ws)
	case TIOCGWINSZ:
		v, err := unix.IoctlGetWinsize(int(fd), uint(cmd))
		if err == nil {
			*ws = *v
		}
		return err
	}
	return ErrUnsupported
}
