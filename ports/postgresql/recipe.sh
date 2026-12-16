# postgresql: the PostgreSQL object-relational database -- the server
# (postgres, initdb, pg_ctl), the client tools (psql, pg_dump, pg_restore,
# pg_basebackup, ...), libpq with its headers and libpq.pc, the server
# headers for extensions (pg_config, PGXS) and the contrib modules.
#
# QNX 8.0 has no System V shared memory or semaphores and no locale objects
# (locale_t, newlocale, *_l), which PostgreSQL normally takes for granted:
#  - semaphores are unnamed POSIX ones (sem_init in shared memory), as on
#    Linux and FreeBSD;
#  - the main shared memory is an anonymous shared mapping inherited by
#    fork (shared_memory_type = mmap, the default); the small block whose
#    attach count tells a new postmaster that processes of a crashed one are
#    still running is a POSIX shared memory object, and the attach count is
#    a shared flock() on the data directory that every server process
#    inherits (patch 0002);
#  - dynamic shared memory is POSIX shm_open (dynamic_shared_memory_type =
#    posix, initdb's default here) or mmap; "sysv" is not offered;
#  - QNX has only the C/POSIX locale: the libc locale provider accepts "C"
#    and "POSIX", and other collations come from ICU or from the builtin
#    provider (initdb --locale-provider=builtin --builtin-locale=C.UTF-8);
#    QNX's setlocale() answers with composite names, which PostgreSQL and
#    ICU cannot use, so it is wrapped (patch 0003);
#  - SA_RESTART is not available (system calls interrupted by a signal fail
#    with EINTR, which PostgreSQL retries: patch 0004), and the wait event
#    sets use poll() rather than QNX's epoll/signalfd emulation (0005).
# Unix-domain sockets go to /tmp, PostgreSQL's default.
VERSION=19.0
TARBALL=https://ftp.postgresql.org/pub/source/v19.0/postgresql-19.0.tar.bz2
SHA256=a89fd70efbad6a08c7dbed8d4872e3af30170d9e5ca9dc7906523be95b4e692d
DEPS="openssl zlib lz4 zstd icu libxml2 libxslt readline libuuid"
# Time zone data: the tzdata component's files under share/zoneinfo, not a
# second copy compiled at build time (that would need a zic for the build
# machine: meson cannot build PostgreSQL's own one in a cross build).
RUNTIME_DEPS="tzdata"
BUILDSYS=meson
MESON_ARGS_EXTRA=(
  -Dsystem_tzdata=/usr/local/share/zoneinfo
  -Dssl=openssl -Dzlib=enabled -Dlz4=enabled -Dzstd=enabled
  -Dicu=enabled -Dlibxml=enabled -Dlibxslt=enabled
  -Dreadline=enabled -Duuid=e2fs
  # Not on QNX or not ported: GSSAPI/Kerberos, LDAP, PAM, Bonjour, BSD auth,
  # SELinux, systemd, libnuma, io_uring, LLVM JIT, DTrace.
  -Dgssapi=disabled -Dldap=disabled -Dpam=disabled -Dbonjour=disabled
  -Dbsd_auth=disabled -Dselinux=disabled -Dsystemd=disabled
  -Dlibnuma=disabled -Dliburing=disabled -Dllvm=disabled -Ddtrace=disabled
  # OAuth device flow in libpq (libpq-oauth): left out for now.
  -Dlibcurl=disabled
  # Procedural languages other than PL/pgSQL: left out for now.
  -Dplperl=disabled -Dplpython=disabled -Dpltcl=disabled
  # Messages stay in English (no gettext catalogs).
  -Dnls=disabled
  # The documentation is on postgresql.org; the TAP tests run on the build
  # machine, which cannot execute these programs.
  -Ddocs=disabled -Ddocs_pdf=disabled -Dtap_tests=disabled
)
