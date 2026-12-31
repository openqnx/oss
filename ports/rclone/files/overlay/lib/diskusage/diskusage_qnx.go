package diskusage

import (
	"golang.org/x/sys/unix"
)

// New returns the disk status for dir (QNX has statvfs(), not statfs()).
func New(dir string) (info Info, err error) {
	var s unix.Statvfs_t
	if err = unix.Statvfs(dir, &s); err != nil {
		return info, err
	}
	info.Free = s.Bfree * s.Frsize
	info.Available = s.Bavail * s.Frsize
	info.Total = s.Blocks * s.Frsize
	return info, nil
}
