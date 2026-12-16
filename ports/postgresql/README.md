# postgresql 19.0

> PostgreSQL object-relational database: server, client programs (psql, pg_dump, pgbench), libpq and contrib extensions

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://ftp.postgresql.org/pub/source/v19.0/postgresql-19.0.tar.bz2 |
| SHA-256 | `a89fd70efbad6a08c7dbed8d4872e3af30170d9e5ca9dc7906523be95b4e692d` |
| Build system | Meson |
| QNX patches | 5 |
| Build dependencies | [`openssl`](../openssl/) [`zlib`](../zlib/) [`lz4`](../lz4/) [`zstd`](../zstd/) [`icu`](../icu/) [`libxml2`](../libxml2/) [`libxslt`](../libxslt/) [`readline`](../readline/) [`libuuid`](../libuuid/) |
| Run-time dependencies | [`icu`](../icu/) [`libuuid`](../libuuid/) [`libxml2`](../libxml2/) [`libxslt`](../libxslt/) [`lz4`](../lz4/) [`openssl`](../openssl/) [`readline`](../readline/) [`zlib`](../zlib/) [`zstd`](../zstd/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_postgresql_libpq`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `postgresql` (programs, shared libraries, run-time data) and `postgresql-dev` (headers, pkg-config/CMake files, static libraries; needs `postgresql`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`postgresql`](https://openqnx.github.io/oss/package/x86_64/postgresql.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/postgresql.html)) · [`postgresql-dev`](https://openqnx.github.io/oss/package/x86_64/postgresql-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/postgresql-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add postgresql` (dependencies come along); one version: `apk add postgresql=<version>` | `apk del postgresql` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install postgresql` (dependencies first) | `oss-get remove postgresql` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`postgresql-dev` the same way, by its own name (`apk add postgresql-dev`, `oss-get install postgresql-dev`, by hand with its own file and list `postgresql-dev.list`); remove it before `postgresql`, which it needs.

```sh
# on the QNX target, as root
apk add postgresql postgresql-dev
apk add qnx-test-postgresql-libpq && /usr/local/bin/qnx-port-tests/test_postgresql_libpq    # its on-target test, from tests-8.0.6-<arch>-p
apk del postgresql postgresql-dev qnx-test-postgresql-libpq
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/postgresql.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/postgresql.list
rm var/lib/manual/postgresql.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild postgresql` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (20 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild openssl zlib lz4 zstd icu libxml2 libxslt readline libuuid
```

<details><summary>Full build chain (20)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`icu`](../icu/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`libuuid`](../libuuid/) [`libxml2`](../libxml2/) [`libxslt`](../libxslt/) [`lz4`](../lz4/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://ftp.postgresql.org/pub/source/v19.0/postgresql-19.0.tar.bz2
mkdir -p dist src/postgresql
curl -fL -o dist/$(basename $URL) $URL
echo "a89fd70efbad6a08c7dbed8d4872e3af30170d9e5ca9dc7906523be95b4e692d  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/postgresql --strip-components=1
```

### 3. Apply the QNX patches

5 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/postgresql < ports/postgresql/patches/0001-qnx-platform.patch
patch -p1 -d src/postgresql < ports/postgresql/patches/0002-qnx-shared-memory.patch
patch -p1 -d src/postgresql < ports/postgresql/patches/0003-qnx-locale-objects.patch
patch -p1 -d src/postgresql < ports/postgresql/patches/0004-qnx-no-sa-restart.patch
patch -p1 -d src/postgresql < ports/postgresql/patches/0005-qnx-poll-not-epoll.patch
```

**[`0001-qnx-platform.patch`](patches/0001-qnx-platform.patch)** — Build for QNX: a host system branch, port header and PGXS makefile

> PostgreSQL's meson build stops with "unknown host system: qnx". QNX gets a
> branch of its own: unnamed POSIX semaphores (sem_init with pshared in the
> shared memory, which works between processes on QNX; System V semaphores
> do not exist there), and _QNX_SOURCE for the QNX extensions to POSIX that
> the code uses (flock, BSD socket options). src/include/port/qnx.h becomes
> pg_config_os.h: fdatasync for the WAL by default, as on Linux and FreeBSD,
> rather than open_datasync. src/makefiles/Makefile.qnx is the Makefile.port
> of PGXS for building extensions: Makefile.linux with a plain DT_RPATH, the
> form PostgreSQL's own binaries get on QNX.

Touches: `meson.build`, `src/include/port/qnx.h`, `src/makefiles/Makefile.qnx` · Upstream status: QNX-specific

**[`0002-qnx-shared-memory.patch`](patches/0002-qnx-shared-memory.patch)** — Shared memory without System V IPC on QNX

> QNX has no System V shared memory: no <sys/shm.h>, no shmget, shmat, shmdt
> or shmctl. The main shared memory of the server is an anonymous shared
> mapping inherited by fork() (shared_memory_type = mmap, the default), which
> QNX supports; sysv_shmem.c still needs a small System V segment for the
> header and, above all, for its attach count, by which a new postmaster sees
> that processes of a crashed one still use the data directory.
>
> sysv_shmem.c gets the four calls on QNX: a segment is a POSIX shared memory
> object (shm_open) named after its ID, and the attach count is a shared
> flock() on the data directory taken by each attach. Postmaster children
> inherit that descriptor through fork() as they inherit the mapping, and
> QNX's flock() belongs to the open file description (measured on QNX 8.0
> x86_64 and aarch64le: a lock taken before fork() stays held while any
> process still has the descriptor open, and is released when the last one
> closes it or exits; flock() works on directories but not on shared memory
> objects). IPC_STAT reports one attachment when an exclusive non-blocking
> flock() on the directory fails, none when it succeeds; a crashed server's
> surviving backends thus keep a new postmaster from starting, as with System
> V segments, and a stale segment is removed once they are gone.
>
> Dynamic shared memory: the "sysv" implementation is left out on QNX (it
> calls shmget directly), POSIX shm_open stays the default, and initdb falls
> back to "mmap" instead of "sysv" when shm_open fails.

Touches: `src/backend/port/sysv_shmem.c`, `src/backend/storage/ipc/dsm_impl.c`, `src/bin/initdb/initdb.c`, `src/include/storage/dsm_impl.h` · Upstream status: QNX-specific

**[`0003-qnx-locale-objects.patch`](patches/0003-qnx-locale-objects.patch)** — Locale objects for QNX, which has only the C locale; setlocale() names

> QNX 8.0 has no POSIX.1-2008 locale objects: no locale_t, newlocale(),
> uselocale(), freelocale() and none of the *_l() functions, which
> PostgreSQL requires. It also has only the C (POSIX) locale, so a locale
> object can stand for nothing else and each *_l() function is exactly its
> plain counterpart: pg_config_os.h provides them that way. newlocale()
> accepts "C" and "POSIX" and fails with ENOENT for any other name, which
> PostgreSQL reports as missing locale data; other collations come from ICU
> or the builtin provider. mbstowcs_l(), wcstombs_l() and localeconv_l() are
> not defined: PostgreSQL has fallbacks of its own for them.
>
> QNX's setlocale() also keeps a composite state once the categories are
> set one by one, even when they all name the same locale, and answers with
> the whole of it ("collate:C;ctype:C;monetary:C;numeric:C;time:C;messages:C",
> or "POSIX;collate:C" when one differs; measured on QNX 8.0), where POSIX
> specifies the category's own name. initdb recorded that string as the
> database's collation, and the server then failed with 'could not create
> locale "POSIX;collate:C"'. Worse, ICU takes its default locale from libc's
> setlocale(LC_MESSAGES, NULL) and crashes on a composite name in
> uloc_getDefault() (ICU 76; a short C program shows it), so opening any ICU
> collator killed the backend. setlocale() is wrapped: "POSIX", the same
> locale as "C" on QNX, is set as "C", also when it comes from an empty
> environment; once every category names the same locale the state is set
> again with LC_ALL, which QNX keeps as a plain name; and the answer for one
> category is that category's own name, which QNX accepts back. A category
> set to another locale (QNX's "C-TRADITIONAL") still leaves a composite
> state.

Touches: `src/include/port/qnx.h` · Upstream status: QNX-specific

**[`0004-qnx-no-sa-restart.patch`](patches/0004-qnx-no-sa-restart.patch)** — SA_RESTART is 0 on QNX, which does not restart interrupted calls

> QNX 8.0's <signal.h> has SA_RESTART commented out ("not supported yet"),
> so pqsignal.c did not compile. On QNX a system call interrupted by a
> signal fails with EINTR whatever the flags; PostgreSQL retries on EINTR in
> the places a signal can interrupt (file and socket I/O in fd.c, xlog.c,
> pqcomm.c and libpq, the wait event sets), so the flag is defined as 0.
> One place relied on SA_RESTART: pg_basebackup catches SIGCHLD from its WAL
> streaming child and then waits for that child with waitpid(), which the
> same SIGCHLD interrupted ("could not wait for child process: Interrupted
> function call", measured on QNX 8.0). The wait is retried on EINTR.

Touches: `src/include/port/qnx.h`, `src/bin/pg_basebackup/pg_basebackup.c` · Upstream status: QNX-specific

**[`0005-qnx-poll-not-epoll.patch`](patches/0005-qnx-poll-not-epoll.patch)** — Wait events with poll() and a self-pipe on QNX, not epoll and signalfd

> QNX's <sys/epoll.h> and <sys/signalfd.h> belong to its Linux emulation
> libraries (libepoll, libsignalfd). waiteventset.c did not compile with
> them: EPOLLRDHUP is not defined, and <sys/signalfd.h> includes
> <sys/neutrino.h>, whose STATE_RUNNING and other thread-state macros clash
> with PostgreSQL's BackendState enum. The headers are not looked for on
> QNX, so the server waits with QNX's native poll() and wakes itself with a
> self-pipe, the portable implementation PostgreSQL also uses elsewhere.

Touches: `meson.build` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/postgresql src/postgresql \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dsystem_tzdata=/usr/local/share/zoneinfo \
      -Dssl=openssl \
      -Dzlib=enabled \
      -Dlz4=enabled \
      -Dzstd=enabled \
      -Dicu=enabled \
      -Dlibxml=enabled \
      -Dlibxslt=enabled \
      -Dreadline=enabled \
      -Duuid=e2fs \
      # \
      Not \
      on \
      QNX \
      or \
      not \
      ported: \
      GSSAPI/Kerberos, \
      LDAP, \
      PAM, \
      Bonjour, \
      BSD \
      auth, \
      # \
      SELinux, \
      systemd, \
      libnuma, \
      io_uring, \
      LLVM \
      JIT, \
      DTrace. \
      -Dgssapi=disabled \
      -Dldap=disabled \
      -Dpam=disabled \
      -Dbonjour=disabled \
      -Dbsd_auth=disabled \
      -Dselinux=disabled \
      -Dsystemd=disabled \
      -Dlibnuma=disabled \
      -Dliburing=disabled \
      -Dllvm=disabled \
      -Ddtrace=disabled \
      # \
      OAuth \
      device \
      flow \
      in \
      libpq \
      (libpq-oauth): \
      left \
      out \
      for \
      now. \
      -Dlibcurl=disabled \
      # \
      Procedural \
      languages \
      other \
      than \
      PL/pgSQL: \
      left \
      out \
      for \
      now. \
      -Dplperl=disabled \
      -Dplpython=disabled \
      -Dpltcl=disabled \
      # \
      Messages \
      stay \
      in \
      English \
      (no \
      gettext \
      catalogs). \
      -Dnls=disabled \
      # \
      The \
      documentation \
      is \
      on \
      postgresql.org; \
      the \
      TAP \
      tests \
      run \
      on \
      the \
      build \
      # \
      machine, \
      which \
      cannot \
      execute \
      these \
      programs. \
      -Ddocs=disabled \
      -Ddocs_pdf=disabled \
      -Dtap_tests=disabled
ninja -C build/$QNX_ARCH/postgresql
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/postgresql install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- postgresql: the PostgreSQL object-relational database -- the server (postgres, initdb, pg_ctl), the client tools (psql, pg_dump, pg_restore, pg_basebackup, ...), libpq with its headers and libpq.pc, the server headers for extensions (pg_config, PGXS) and the contrib modules. QNX 8.0 has no System V shared memory or semaphores and no locale objects (locale_t, newlocale, *_l), which PostgreSQL normally takes for granted: - semaphores are unnamed POSIX ones (sem_init in shared memory), as on Linux and FreeBSD; - the main shared memory is an anonymous shared mapping inherited by fork (shared_memory_type = mmap, the default); the small block whose attach count tells a new postmaster that processes of a crashed one are still running is a POSIX shared memory object, and the attach count is a shared flock() on the data directory that every server process inherits (patch 0002); - dynamic shared memory is POSIX shm_open (dynamic_shared_memory_type = posix, initdb's default here) or mmap; "sysv" is not offered; - QNX has only the C/POSIX locale: the libc locale provider accepts "C" and "POSIX", and other collations come from ICU or from the builtin provider (initdb --locale-provider=builtin --builtin-locale=C.UTF-8); QNX's setlocale() answers with composite names, which PostgreSQL and ICU cannot use, so it is wrapped (patch 0003); - SA_RESTART is not available (system calls interrupted by a signal fail with EINTR, which PostgreSQL retries: patch 0004), and the wait event sets use poll() rather than QNX's epoll/signalfd emulation (0005). Unix-domain sockets go to /tmp, PostgreSQL's default.
- Time zone data: the tzdata component's files under share/zoneinfo, not a second copy compiled at build time (that would need a zic for the build machine: meson cannot build PostgreSQL's own one in a cross build).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH postgresql`.

### 5. What it installs

1385 files under `/usr/local`: 12 shared-library entries, 37 programs, 945 headers.

```
/usr/local/lib/libecpg.so
/usr/local/lib/libecpg.so.6
/usr/local/lib/libecpg.so.6.19
/usr/local/lib/libecpg_compat.so
/usr/local/lib/libecpg_compat.so.3
/usr/local/lib/libecpg_compat.so.3.19
/usr/local/lib/libpgtypes.so
/usr/local/lib/libpgtypes.so.3
/usr/local/lib/libpgtypes.so.3.19
/usr/local/lib/libpq.so
/usr/local/lib/libpq.so.5
/usr/local/lib/libpq.so.5.19
/usr/local/bin/clusterdb
/usr/local/bin/createdb
/usr/local/bin/createuser
/usr/local/bin/dropdb
...
```

The complete list is `stage/<arch>/.manifest/postgresql` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa postgresql
ls dists/8.0/*/ | grep '^postgresql-'
```

This writes `postgresql-<ver>-r0.tar.gz` (run time) and `postgresql-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add postgresql
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/postgresql-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/postgresql-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_postgresql_libpq`](../../tests/src/) links postgresql the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-postgresql-libpq`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-postgresql-libpq
/usr/local/bin/qnx-port-tests/test_postgresql_libpq
```

```
== postgresql ==
  ok   ...
PASS postgresql
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_postgresql_libpq` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_postgresql_libpq`](../../tests/src/) -- a program linked against postgresql the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - PQlibVersion() is 19 or later
   - libpq is thread safe
   - PQconninfoParse accepts a conninfo string
   - the parsed port, dbname and quoted application_name
   - an unknown keyword is refused by name
   - pg_char_to_encoding(\"UTF8\")
   - connecting to a socket that is not there fails with ENOENT
   - PQconnectdb
   - PQserverVersion is 19 or later
   - protocol version 3
   - server_encoding UTF8
   - client encoding UTF8
   - PQexecParams with text parameters
   - result column 1 is int4 (OID 23)
   - binary parameter and binary result
   - PQprepare
   - PQexecPrepared three times: 1 + 4 + 9
   - CREATE TEMP TABLE
   - a transaction rolled back (PQtransactionStatus in and after it)
   - COPY FROM STDIN starts
   - PQputCopyEnd
   - COPY FROM: 100 rows
   - COPY TO STDOUT: the 10 expected lines
   - a syntax error: SQLSTATE 42601
   - a duplicate key: SQLSTATE 23505
   - ... and 11 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | postgresql 19.0-r0 | ✅ PASS | 2026-12-13 | [log](../../tests/logs/8.0.6/aarch64le/postgresql-19.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | postgresql 19.0-r0 | ✅ PASS | 2026-12-13 | [log](../../tests/logs/8.0.6/x86_64/postgresql-19.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **19.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add postgresql=<version>`), sources in `ported/postgresql/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates postgresql`; port one with `scripts/port-update postgresql`.

<details><summary>recipe.sh</summary>

```bash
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
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
