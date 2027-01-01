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
VERSION=7.5
TARBALL=https://github.com/smartmontools/smartmontools/releases/download/RELEASE_7_5/smartmontools-7.5.tar.gz
SHA256=690b83ca331378da9ea0d9d61008c4b22dde391387b9bbad7f29387f2595f76e
BUILDSYS=autotools
# The drive database is matched with POSIX regular expressions, which QNX
# keeps in libregex rather than libc.
CONF_ENV=( LIBS=-lregex
  # "smartctl -V" prints the configure arguments, which name the directories
  # of the build machine. With SOURCE_DATE_EPOCH (here: the time of the 7.5
  # release) smartmontools leaves them out and prints this time instead.
  SOURCE_DATE_EPOCH=1745999024 )
CONF_ARGS_EXTRA=(
  # smartd.conf and smartd_warning.sh belong to the package tree's own etc.
  --sysconfdir=/usr/local/etc --localstatedir=/usr/local/var
  # NVMe disks are part of "smartctl --scan" and of smartd's DEVICESCAN.
  --with-nvme-devicescan=yes
  # No init system to install scripts for; no capability or SELinux library.
  --with-initscriptdir=no --with-systemdsystemunitdir=no --with-systemdenvfile=no
  --with-libsystemd=no --with-libcap-ng=no --with-selinux=no
  # update-smart-drivedb would download a newer drivedb.h and write it over
  # the file of this package. The database of the release is built in and
  # installed as share/smartmontools/drivedb.h.
  --with-update-smart-drivedb=no --with-gnupg=no
)
