# smartmontools: smartctl prints what a disk records about its own health
# (SMART): identity, health status, attributes, temperature, error and
# self-test logs of ATA/SATA and NVMe disks ("smartctl -a /dev/hd0",
# "smartctl --scan"). smartd checks the disks named in smartd.conf at
# intervals and reports changes. Both need root to reach a disk.
#
# The disks are those of the devb-* block drivers (/dev/hd<n>, or
# /dev/nvme<n> when devb-nvme runs with "disk name=nvme"). SATA disks are
# reached through the drivers' SCSI pass-through, NVMe disks through the
# NVMe pass-through of devb-nvme.
VERSION=8.0
TARBALL=https://github.com/smartmontools/smartmontools/releases/download/v8.0/smartmontools-8.0.tar.gz
SHA256=3498fe1fdd1f469a8c762441a3b254bbfbccd46d80a471887bc7df24f4735832
BUILDSYS=autotools
# The drive database is matched with POSIX regular expressions, which QNX
# keeps in libregex rather than libc.
CONF_ENV=( LIBS=-lregex
  # "smartctl -V" prints the configure arguments, which name the directories
  # of the build machine. With SOURCE_DATE_EPOCH (here: the time of the 8.0
  # release) smartmontools leaves them out and prints this time instead.
  SOURCE_DATE_EPOCH=1798712174 )
CONF_ARGS_EXTRA=(
  # smartd.conf and smartd_warning.sh belong to the package tree's own etc.
  --sysconfdir=/usr/local/etc --localstatedir=/usr/local/var
  # patches/0001 is written for the current device interface: leave out
  # dev_legacy.cpp, which upstream adds for its old QNX file.
  --with-os-deps=os_qnxnto.lo
  # libsmartmon, new in 8.0, stays inside the programs: upstream calls its
  # interface work in progress (namespace v0).
  --with-devel=no --disable-shared
  # No init system to install scripts for; no capability library.
  --with-initscriptdir=no --with-smartd-service-file=no --with-systemdenvfile=no
  --with-libsystemd=no --with-libcap-ng=no
  # update-smart-drivedb would download a newer drivedb.h and write it over
  # the file of this package. The database of the release is built in and
  # installed as share/smartmontools/drivedb.h.
  --with-update-smart-drivedb=no --with-gnupg=no
)
