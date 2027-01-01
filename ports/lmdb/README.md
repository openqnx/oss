# lmdb 1.0.2

> Lightning Memory-Mapped Database: embedded transactional key-value store

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/LMDB/lmdb.git (tag `LMDB_1.0.2`) |
| Build system | custom (see recipe) |
| QNX patches | 3 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_lmdb`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `lmdb` (programs, shared libraries, run-time data) and `lmdb-dev` (headers, pkg-config/CMake files, static libraries; needs `lmdb`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`lmdb`](https://openqnx.github.io/oss/package/x86_64/lmdb.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/lmdb.html)) · [`lmdb-dev`](https://openqnx.github.io/oss/package/x86_64/lmdb-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/lmdb-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add lmdb` (dependencies come along); one version: `apk add lmdb=<version>` | `apk del lmdb` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install lmdb` (dependencies first) | `oss-get remove lmdb` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`lmdb-dev` the same way, by its own name (`apk add lmdb-dev`, `oss-get install lmdb-dev`, by hand with its own file and list `lmdb-dev.list`); remove it before `lmdb`, which it needs.

```sh
# on the QNX target, as root
apk add lmdb lmdb-dev
apk add qnx-test-lmdb && /usr/local/bin/qnx-port-tests/test_lmdb    # its on-target test, from tests-8.0.6-<arch>-l
apk del lmdb lmdb-dev qnx-test-lmdb
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/lmdb.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/lmdb.list
rm var/lib/manual/lmdb.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild lmdb` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

No other component has to be built first.

### 2. Get the upstream source

```bash
git clone --depth 1 -b LMDB_1.0.2 --recurse-submodules --shallow-submodules \
    https://github.com/LMDB/lmdb.git src/lmdb
```

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/lmdb < ports/lmdb/patches/0001-qnx-file-size-is-map-size.patch
patch -p1 -d src/lmdb < ports/lmdb/patches/0002-qnx-write-through-a-writable-mapping.patch
patch -p1 -d src/lmdb < ports/lmdb/patches/0003-qnx-destroy-stale-lock-mutexes.patch
```

**[`0001-qnx-file-size-is-map-size.patch`](patches/0001-qnx-file-size-is-map-size.patch)** — Set the data file to the map size on QNX: mmap() does not map past the end of a file.

> QNX's mmap() does not map more than the file size: mapping the data file
> with the environment's map size fails with ENXIO ("No such device or
> address") as long as the file is smaller, so mdb_env_open() failed for every
> new environment. LMDB's Windows code has the same restriction and sets the
> file size to the map size when the environment is opened; do the same on
> QNX. Consequence: data.mdb occupies the configured map size
> (mdb_env_set_mapsize, default 1 MiB) on disk from the start.
>
> A read-only environment cannot change the file. It maps no more than the
> file has, which is what a copy made by mdb_env_copy() or mdb_copy needs: a
> copy is only as large as its data. (A file shorter than one page holds no
> environment; it is mapped with the map size as before and fails.)
>
>
> LMDB 1.0: the same holds with MDB_REMAP_CHUNKS (encryption turns it on), where
> chunks of the file are mapped on demand, so the size is set there too and
> again when mdb_env_set_mapsize() is called on an open environment. A raw
> partition (MDB_RAWPART) is left alone.

Touches: `libraries/liblmdb/mdb.c` · Upstream status: QNX-specific

**[`0002-qnx-write-through-a-writable-mapping.patch`](patches/0002-qnx-write-through-a-writable-mapping.patch)** — Write the data file through a writable mapping on QNX: write() does not show in an existing mapping.

> LMDB reads through a read-only MAP_SHARED mapping of the data file and, by
> default, writes with pwrite()/writev(), relying on one page cache behind
> both. On QNX a write() to a file does not appear in a mapping of it that
> already exists: after the first commit a read transaction found none of the
> keys, and later operations crashed on the stale pages. Mappings of one file
> do share their pages, within a process and between processes.
>
> So, without MDB_WRITEMAP, keep a second, writable mapping of the data file
> and store pages and meta pages through it (mdb_qnx_pwrite), msync() it where
> upstream syncs the descriptor. The read-only mapping, and with it the
> protection against stray writes and nested transactions, stay as upstream
> has them. Unless MDB_FIXEDMAP is set, the meta pages of a new environment
> are written before anything is mapped, with pwrite() as before.
>
>
> LMDB 1.0: the view is also kept with MDB_REMAP_CHUNKS (the chunks mapped on
> demand are mappings of the file like me_map), mdb_env_incr_loadfd() stores
> its pages through it instead of write(), and in MDB_WRITEMAP mode
> mdb_qnx_pwrite() stores into me_map itself.

Touches: `libraries/liblmdb/mdb.c` · Upstream status: QNX-specific

**[`0003-qnx-destroy-stale-lock-mutexes.patch`](patches/0003-qnx-destroy-stale-lock-mutexes.patch)** — Destroy the lock file's mutexes before initialising them on QNX.

> A process-shared mutex on QNX is also a kernel object, found by the place of
> the mutex in the lock file. Upstream never destroys the two mutexes in
> lock.mdb, so the kernel objects outlive the processes that used them, and
> the next process that initialises the lock file got EEXIST ("File exists")
> from pthread_mutex_init(): an environment could not be opened again after a
> process had left without mdb_env_close(), and neither for writing after a
> read-only open. The initialisation runs under the exclusive lock on the lock
> file, so nobody else is using the mutexes: destroy them first.

Touches: `libraries/liblmdb/mdb.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/lmdb; B=build/$QNX_ARCH/lmdb; mkdir -p $B
```

```bash
do_configure() { :; }
```

```bash
do_build() {
  cd "$B"
  local L="$S/libraries/liblmdb"
  local CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET"
  local CFLAGS="-O2 -g -W -Wall -Wno-unused-parameter -D_QNX_SOURCE -fPIC -I$L"
  for f in mdb midl module; do $CC $CFLAGS -c "$L/$f.c" -o $f.o || return 1; done
  $CC -shared -Wl,-soname,liblmdb.so.1 -o liblmdb.so.1.0 mdb.o midl.o module.o || return 1
  "$QNX_HOST/usr/bin/nto${QNX_CPU}-ar" rcs liblmdb.a mdb.o midl.o module.o || return 1
  ln -sf liblmdb.so.1.0 liblmdb.so.1; ln -sf liblmdb.so.1.0 liblmdb.so
  for t in $LMDB_TOOLS; do $CC $CFLAGS "$L/$t.c" -o $t -L. -llmdb || return 1; done
}
```

```bash
do_install() {
  local L="$S/libraries/liblmdb"
  install -d "$STAGE$PREFIX/lib/pkgconfig" "$STAGE$PREFIX/include" "$STAGE$PREFIX/bin" "$STAGE$PREFIX/share/man/man1"
  install -m644 "$B/liblmdb.so.1.0" "$B/liblmdb.a" "$STAGE$PREFIX/lib/"
  cp -a "$B/liblmdb.so.1" "$B/liblmdb.so" "$STAGE$PREFIX/lib/"
  install -m644 "$L/lmdb.h" "$STAGE$PREFIX/include/"
  for t in $LMDB_TOOLS; do install -m755 "$B/$t" "$STAGE$PREFIX/bin/"; install -m644 "$L/$t.1" "$STAGE$PREFIX/share/man/man1/"; done
  cat > "$STAGE$PREFIX/lib/pkgconfig/lmdb.pc" <<PC
prefix=$PREFIX
libdir=\${prefix}/lib
includedir=\${prefix}/include

Name: lmdb
Description: Lightning Memory-Mapped Database
URL: https://www.symas.com/lmdb
Version: $VERSION
Libs: -L\${libdir} -llmdb
Cflags: -I\${includedir}
PC
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- lmdb: Lightning Memory-Mapped Database, OpenLDAP's embedded key-value store (B+tree in a memory-mapped file, ACID transactions, one writer and many readers without locks on the read path). Library liblmdb and the tools mdb_stat, mdb_copy, mdb_dump, mdb_load, mdb_drop. 1.0 changed the file format: a 0.9 environment is not opened (MDB_VERSION_MISMATCH); export it with the 0.9 mdb_dump and import it with mdb_load (upstream upgrading.doc).
- Upstream's Makefile (libraries/liblmdb) builds with the host's gcc. Built here by hand with qcc, with the names that Makefile gives since 1.0 (liblmdb.so.1.0, soname liblmdb.so.1; 0.9 was liblmdb.so.0 here). module.c (mdb_modload: loads a checksum/encryption module with dlopen) is part of the library since 1.0. Upstream's sample module crypto.lm (libsodium) is not built by its 'all' target either. 0001: on QNX the data file is as large as the map size from the start (mmap() does not map past the end of a file); choose mdb_env_set_mapsize with the disk in mind. 0002: a write() does not show in an existing mapping of the file on QNX; pages are stored through a second, writable mapping instead. 0003: the lock file's process-shared mutexes are destroyed before they are initialised again (pthread_mutex_init: EEXIST otherwise).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH lmdb`.

### 5. What it installs

16 files under `/usr/local`: 3 shared-library entries, 5 programs, 1 headers.

```
/usr/local/lib/liblmdb.so
/usr/local/lib/liblmdb.so.1
/usr/local/lib/liblmdb.so.1.0
/usr/local/bin/mdb_copy
/usr/local/bin/mdb_drop
/usr/local/bin/mdb_dump
/usr/local/bin/mdb_load
/usr/local/bin/mdb_stat
```

The complete list is `stage/<arch>/.manifest/lmdb` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa lmdb
ls dists/8.0/*/ | grep '^lmdb-'
```

This writes `lmdb-<ver>-r0.tar.gz` (run time) and `lmdb-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add lmdb
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/lmdb-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/lmdb-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_lmdb`](../../tests/src/) links lmdb the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-lmdb`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-lmdb
/usr/local/bin/qnx-port-tests/test_lmdb
```

```
== lmdb ==
  ok   ...
PASS lmdb
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_lmdb` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_lmdb`](../../tests/src/) -- a program linked against lmdb the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - mdb_version is 1.0.2
   - temporary directory
   - mdb_env_create
   - map size 16 MiB, 4 named databases
   - mdb_env_open
   - write transaction, main database
   - 1000 keys committed in one transaction
   - read transaction
   - key0123 -> value-861
   - key0999 -> value-6993
   - a missing key is MDB_NOTFOUND
   - cursor
   - the cursor walks 1000 keys in order, ending at key0999
   - another transaction overwrites key0123
   - the older read transaction still sees value-861
   - a new read transaction sees the new value
   - a write that will be aborted
   - the aborted write left nothing
   - mdb_del removes key0500
   - a named database 'second'
   - commit
   - main database: 999 keys and the named database's record = 1000 entries
   - 'second' has 1 entry
   - key0001 differs between the two databases
   - environment opened again, read-only
   - ... and 15 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lmdb 0.9.36-r0 | ✅ PASS | 2026-12-02 | [log](../../tests/logs/8.0.6/aarch64le/lmdb-0.9.36-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lmdb 1.0.2-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/lmdb-1.0.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lmdb 1.0.2-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/lmdb-1.0.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lmdb 0.9.36-r0 | ✅ PASS | 2026-12-02 | [log](../../tests/logs/8.0.6/x86_64/lmdb-0.9.36-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lmdb 1.0.2-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/lmdb-1.0.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lmdb 1.0.2-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/lmdb-1.0.2-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.0.2**. Kept from earlier: `0.9.36` ([recipe and patches](versions/0.9.36/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add lmdb=<version>`), sources in `ported/lmdb/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates lmdb`; port one with `scripts/port-update lmdb`.

<details><summary>recipe.sh</summary>

```bash
# lmdb: Lightning Memory-Mapped Database, OpenLDAP's embedded key-value store
# (B+tree in a memory-mapped file, ACID transactions, one writer and many
# readers without locks on the read path). Library liblmdb and the tools
# mdb_stat, mdb_copy, mdb_dump, mdb_load, mdb_drop.
# 1.0 changed the file format: a 0.9 environment is not opened (MDB_VERSION_MISMATCH);
# export it with the 0.9 mdb_dump and import it with mdb_load (upstream upgrading.doc).
VERSION=1.0.2; GIT=https://github.com/LMDB/lmdb.git; REF=LMDB_1.0.2
DEPS=""
BUILDSYS=custom
# Upstream's Makefile (libraries/liblmdb) builds with the host's gcc. Built
# here by hand with qcc, with the names that Makefile gives since 1.0
# (liblmdb.so.1.0, soname liblmdb.so.1; 0.9 was liblmdb.so.0 here). module.c
# (mdb_modload: loads a checksum/encryption module with dlopen) is part of the
# library since 1.0. Upstream's sample module crypto.lm (libsodium) is not
# built by its 'all' target either.
# 0001: on QNX the data file is as large as the map size from the start
# (mmap() does not map past the end of a file); choose mdb_env_set_mapsize
# with the disk in mind.
# 0002: a write() does not show in an existing mapping of the file on QNX;
# pages are stored through a second, writable mapping instead.
# 0003: the lock file's process-shared mutexes are destroyed before they are
# initialised again (pthread_mutex_init: EEXIST otherwise).
LMDB_TOOLS="mdb_stat mdb_copy mdb_dump mdb_load mdb_drop"

do_configure() { :; }

do_build() {
  cd "$B"
  local L="$S/libraries/liblmdb"
  local CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET"
  local CFLAGS="-O2 -g -W -Wall -Wno-unused-parameter -D_QNX_SOURCE -fPIC -I$L"
  for f in mdb midl module; do $CC $CFLAGS -c "$L/$f.c" -o $f.o || return 1; done
  $CC -shared -Wl,-soname,liblmdb.so.1 -o liblmdb.so.1.0 mdb.o midl.o module.o || return 1
  "$QNX_HOST/usr/bin/nto${QNX_CPU}-ar" rcs liblmdb.a mdb.o midl.o module.o || return 1
  ln -sf liblmdb.so.1.0 liblmdb.so.1; ln -sf liblmdb.so.1.0 liblmdb.so
  for t in $LMDB_TOOLS; do $CC $CFLAGS "$L/$t.c" -o $t -L. -llmdb || return 1; done
}

do_install() {
  local L="$S/libraries/liblmdb"
  install -d "$STAGE$PREFIX/lib/pkgconfig" "$STAGE$PREFIX/include" "$STAGE$PREFIX/bin" "$STAGE$PREFIX/share/man/man1"
  install -m644 "$B/liblmdb.so.1.0" "$B/liblmdb.a" "$STAGE$PREFIX/lib/"
  cp -a "$B/liblmdb.so.1" "$B/liblmdb.so" "$STAGE$PREFIX/lib/"
  install -m644 "$L/lmdb.h" "$STAGE$PREFIX/include/"
  for t in $LMDB_TOOLS; do install -m755 "$B/$t" "$STAGE$PREFIX/bin/"; install -m644 "$L/$t.1" "$STAGE$PREFIX/share/man/man1/"; done
  cat > "$STAGE$PREFIX/lib/pkgconfig/lmdb.pc" <<PC
prefix=$PREFIX
libdir=\${prefix}/lib
includedir=\${prefix}/include

Name: lmdb
Description: Lightning Memory-Mapped Database
URL: https://www.symas.com/lmdb
Version: $VERSION
Libs: -L\${libdir} -llmdb
Cflags: -I\${includedir}
PC
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
