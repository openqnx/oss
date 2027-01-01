# gdb 14.2

> GNU debugger

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://ftp.gnu.org/gnu/gdb/gdb-14.2.tar.xz |
| SHA-256 | `2d4dd8061d8ded12b6c63f55e45344881e8226105f4d2a9b234040efa5ce7772` |
| Build system | GNU Autotools |
| QNX patches | 3 |
| Build dependencies | [`gmp`](../gmp/) [`mpfr`](../mpfr/) [`ncurses`](../ncurses/) [`readline`](../readline/) [`expat`](../expat/) [`zlib`](../zlib/) [`libiconv`](../libiconv/) [`xxhash`](../xxhash/) [`xz`](../xz/) [`zstd`](../zstd/) |
| Run-time dependencies | [`expat`](../expat/) [`gmp`](../gmp/) [`libiconv`](../libiconv/) [`mpfr`](../mpfr/) [`ncurses`](../ncurses/) [`readline`](../readline/) [`xxhash`](../xxhash/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gdb`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gdb` (programs, shared libraries, run-time data) and `gdb-dev` (headers, pkg-config/CMake files, static libraries; needs `gdb`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gdb`](https://openqnx.github.io/oss/package/x86_64/gdb.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gdb.html)) · [`gdb-dev`](https://openqnx.github.io/oss/package/x86_64/gdb-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gdb-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gdb` (dependencies come along); one version: `apk add gdb=<version>` | `apk del gdb` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gdb` (dependencies first) | `oss-get remove gdb` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gdb-dev` the same way, by its own name (`apk add gdb-dev`, `oss-get install gdb-dev`, by hand with its own file and list `gdb-dev.list`); remove it before `gdb`, which it needs.

```sh
# on the QNX target, as root
apk add gdb gdb-dev
apk add qnx-test-gdb && /usr/local/bin/qnx-port-tests/test_gdb    # its on-target test, from tests-8.0.6-<arch>-g
apk del gdb gdb-dev qnx-test-gdb
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gdb.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gdb.list
rm var/lib/manual/gdb.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gdb` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (12 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild gmp mpfr ncurses readline expat zlib libiconv xxhash xz zstd
```

<details><summary>Full build chain (12)</summary>

[`expat`](../expat/) [`gettext`](../gettext/) [`gmp`](../gmp/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`mpfr`](../mpfr/) [`ncurses`](../ncurses/) [`readline`](../readline/) [`xxhash`](../xxhash/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://ftp.gnu.org/gnu/gdb/gdb-14.2.tar.xz
mkdir -p dist src/gdb
curl -fL -o dist/$(basename $URL) $URL
echo "2d4dd8061d8ded12b6c63f55e45344881e8226105f4d2a9b234040efa5ce7772  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/gdb --strip-components=1
```

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/gdb < ports/gdb/patches/0001-aports-0001-qnx-gdb-changes.patch
patch -p1 -d src/gdb < ports/gdb/patches/0002-aports-0002-qnx-fix-registers.patch
patch -p1 -d src/gdb < ports/gdb/patches/0003-keep-executable-when-core-program-name-unknown.patch
```

**[`0001-aports-0001-qnx-gdb-changes.patch`](patches/0001-aports-0001-qnx-gdb-changes.patch)** — QNX change from QNX's aports (extra/gdb/0001-qnx-gdb-changes.patch), reduced.

> Taken from qnx-ports/aports extra/gdb -- the APKBUILD the QNX Everywhere 8.0.4r1
> image's package is built from.
>
> Changed here against the aports patch: two of its new headers are not under
> the GPL like the rest of GDB but carry a QNX commercial licence notice, so
> they and the code that needs them are left out.
>
>   gdb/nto-share/dsmsgs.h            not included (pdebug wire protocol messages)
>   gdb/nto-share/qnx_linkmap_note.h  not included (layout of the QNT_LINK_MAP
>                                     core file note)
>   gdb/remote-nto.c                  not included: the "qnx" remote target that
>                                     talks to pdebug on another machine; it is
>                                     built on dsmsgs.h throughout
>   gdb/configure.tgt                 remote-nto.o is not in the QNX object list
>   gdb/nto-tdep.h                    no #include of dsmsgs.h; without
>                                     nto_thread_info::fill (struct tidinfo),
>                                     whose only caller was remote-nto.c
>   gdb/solib-nto.h, gdb/solib-nto.c  no #include of qnx_linkmap_note.h; without
>                                     nto_get_buildid_at and the
>                                     BFD_QNT_LINK_MAP* macros
>   gdb/solib-svr4.c                  without nto_solist_from_qnx_linkmap_note
>                                     and its call in svr4_current_sos_direct
>
> Nothing from the two headers is copied or rewritten: the remaining code used
> no definition of dsmsgs.h, and the link map note reader is removed as a
> whole. Every other part of the aports patch is unchanged. Left as they
> were: two comments that mention dsmsgs.h by name (nto-tdep.h, a comment of
> upstream GDB, and solib-nto.c) and the comment "At most DS_DATA_MAX_SIZE"
> above a literal 1024 in {amd64,i386}-nto-tdep.c.
>
> What this GDB therefore does not have:
>   - "target qnx <device>": debugging a program on another QNX machine through
>     pdebug, with the "upload" and "download" commands and the settings
>     nto-timeout, nto-inherit-env, nto-cwd, nto-executable, nto-force-hwbp and
>     upload-sets-exec. Running programs and attaching to them on the machine
>     GDB itself runs on (nto-procfs.c) does not use any of this.
>   - The shared library list of a core file taken from its QNT_LINK_MAP note
>     (names, load addresses and build ids). For the libraries GDB is left
>     with its generic SVR4 lookup through the dumped memory, and
>     "add-symbol-file" loads one by hand.
>   - The program name of a core file. The removed note reader was also the
>     only code that set it, and nto-tdep.c takes a core file without it for
>     one of another program: it warns and closes the executable. Patch 0003
>     changes that test so that "gdb <program> <core>" keeps the executable.
>     A core file opened without a program ("gdb -c <core>") no longer has
>     its program loaded from the note.
>
> The file list below is that of this reduced patch; the "index" lines of the
> five changed files are those of the aports patch.
>
>
>
> qnx-gdb changes
>
> ---
>  bfd/config.bfd                        |   12 
>  bfd/elf.c                             |    5 
>  bfd/elfnn-aarch64.c                   |    7 
>  gdb/Makefile.in                       |    5 
>  gdb/aarch64-nto-tdep.c                |  574 +++++++
>  gdb/aarch64-nto-tdep.h                |  102 +
>  gdb/amd64-nto-tdep.c                  |  370 +++++
>  gdb/amd64-nto-tdep.h                  |   39 
>  gdb/auxv.c                            |   16 
>  gdb/auxv.h                            |    1 
>  gdb/charset.c                         |   10 
>  gdb/config/nm-nto.h                   |    4 
>  gdb/configure.host                    |    3 
>  gdb/configure.nat                     |   24 
>  gdb/configure.tgt                     |   14 
>  gdb/corelow.c                         |   66 
>  gdb/extension.c                       |    9 
>  gdb/gdb_bfd.c                         |    6 
>  gdb/i386-nto-tdep.c                   |  413 ++---
>  gdb/nm-nto.h                          |   29 
>  gdb/nto-procfs.c                      | 1747 ++++++++++++------------
>  gdb/nto-share/debug.h                 |  305 ++++
>  gdb/nto-tdep.c                        | 1416 +++++++++++++++----
>  gdb/nto-tdep.h                        |  221 ++-
>  gdb/python/py-gdb-readline.c          |   10 
>  gdb/python/python-internal.h          |   24 
>  gdb/python/python.c                   |   42 
>  gdb/solib-nto.c                       |  299 ++++
>  gdb/solib-nto.h                       |   34 
>  gdb/solib-svr4.c                      |   85 +
>  gdb/solib-svr4.h                      |   19 
>  gdb/solib.c                           |   66 
>  gdb/thread.c                          |    6 
>  gdb/unittests/string_view-selftests.c |    2 
>  gdbsupport/common-defs.h              |    2 
>  gdbsupport/enum-flags.h               |   20 
>  gdbsupport/signals.cc                 |   19 
>  gnulib/configure                      |    2 
>  gnulib/import/getcwd.c                |   15 
>  gnulib/import/inet_ntop.c             |    2 
>  gnulib/import/m4/getcwd-path-max.m4   |    2 
>  gnulib/import/m4/getcwd.m4            |    2 
>  include/elf/common.h                  |   12 
>  include/elf/external.h                |    8 
>  include/gdb/signals.def               |   15 
>  libiberty/pex-unix.c                  |    2 
>  46 files changed, 4597 insertions(+), 1489 deletions(-)
>  create mode 100644 gdb/aarch64-nto-tdep.c
>  create mode 100644 gdb/aarch64-nto-tdep.h
>  create mode 100644 gdb/amd64-nto-tdep.c
>  create mode 100644 gdb/amd64-nto-tdep.h
>  create mode 100644 gdb/nm-nto.h
>  create mode 100644 gdb/nto-share/debug.h
>  create mode 100644 gdb/solib-nto.c
>  create mode 100644 gdb/solib-nto.h

Touches: `bfd/config.bfd`, `bfd/elf.c`, `bfd/elfnn-aarch64.c`, `gdb/Makefile.in`, `gdb/aarch64-nto-tdep.c`, `gdb/aarch64-nto-tdep.h` … · Upstream status: QNX-specific

**[`0002-aports-0002-qnx-fix-registers.patch`](patches/0002-aports-0002-qnx-fix-registers.patch)** — QNX change from QNX's aports (extra/gdb/0002-qnx-fix-registers.patch).

> Taken from qnx-ports/aports extra/gdb -- the APKBUILD the QNX Everywhere 8.0.4r1
> image's package is built from.
>
>
> fix nto_procfs::fetch_registers
>
> CLT-10000
> ---
>  gdb/nto-procfs.c | 55 ++++++++++++++++++++++++++++++------------------
>  1 file changed, 35 insertions(+), 20 deletions(-)

Touches: `gdb/nto-procfs.c` · Upstream status: QNX-specific

**[`0003-keep-executable-when-core-program-name-unknown.patch`](patches/0003-keep-executable-when-core-program-name-unknown.patch)** — Keep the executable when the program name of a core file is not known.

> nto_inferior_created_listener (added by patch 0001) decides whether a core
> file matches the loaded executable by one test: is the program name of the
> core file set. In the aports patch that name was filled in by the reader of
> the QNT_LINK_MAP note (nto_solist_from_qnx_linkmap_note in solib-svr4.c), and
> by nothing else -- BFD's QNX core note code does not set it. This port leaves
> that reader out (see the header of patch 0001), so the name is never set and
> the test took every core file for a mismatch: "gdb <program> <core>" warned
> "core file may not match specified executable file." and closed the
> executable, also when the executable was the right one.
>
> With the name unknown there is nothing to compare, so no verdict is given:
> no warning, and the executable stays loaded. The branch for a known name is
> unchanged. What is lost is the warning for a core file that really belongs
> to another program: GDB's generic check (validate_files) compares the same
> program name and so cannot tell either. Giving the right executable is up
> to the user.

Touches: `gdb/nto-tdep.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/gdb; B=build/$QNX_ARCH/gdb; mkdir -p $B
```

```bash
do_build() { make -C "$B" -j"$(nproc)" V=1; }
```

```bash
do_install() { make -C "$B" DESTDIR="$STAGE" install-gdb maybe-install-gdbserver; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- GNU debugger, running on the target. Version as in the QNX Everywhere 8.0.4r1 image.
- Also linked at run time (found by scripts/gen-dependency-index): libiconv xxhash xz zstd
- With Automake's silent rules, a bfd rule passes its "@echo" prefix to depcomp as the command ("@echo: command not found"); build verbosely.
- Patch 0001 is the aports patch without its two headers that are under a QNX commercial licence instead of the GPL (gdb/nto-share/dsmsgs.h and qnx_linkmap_note.h) and without the code built on them; the patch's own header lists every difference. Not in this build because of that: - the "qnx" remote target (remote-nto.c): debugging a program on another QNX machine through pdebug ("target qnx <device>", upload, download); - the shared library list of a core file read from its QNT_LINK_MAP note. - the program name of a core file, which the same note reader set. The aports code takes a core file without that name for one of another program and closes the executable; patch 0003 makes it keep the executable given on the command line ("gdb <program> <core>"). Kept: running and attaching to programs on the machine itself (nto-procfs), threads, registers, shared libraries of a live process. Core files open with the program named by the user; their libraries are found only as far as GDB's generic SVR4 lookup in the dumped memory gets. The QNX (nto) target code in the aports patch is guarded by __QNXTARGET__, which aports' APKBUILD defines on the command line.
- Install gdb only (maybe-install-gdbserver does nothing here: gdbserver is not built for QNX). The top-level install also installs the libbfd, libopcodes and libctf that gdb builds for itself -- static archives and headers that are the binutils component's, which then had two owners.
- gdb's own include/ (md5.h, sha1.h) ahead of the staging tree's: libmd's staged md5.h otherwise hides include/md5.h and libiberty's md5.c fails on an undefined struct md5_ctx -- as for binutils.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gdb`.

### 5. What it installs

37 files under `/usr/local`, 2 programs, 1 headers.

```
/usr/local/bin/gdb
/usr/local/bin/gdb-add-index
```

The complete list is `stage/<arch>/.manifest/gdb` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gdb
ls dists/8.0/*/ | grep '^gdb-'
```

This writes `gdb-<ver>-r0.tar.gz` (run time) and `gdb-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gdb
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gdb-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gdb-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gdb`](../../tests/src/) links gdb the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gdb`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gdb
/usr/local/bin/qnx-port-tests/test_gdb
```

```
== gdb ==
  ok   ...
PASS gdb
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gdb` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gdb`](../../tests/src/) -- a program linked against gdb the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - info functions finds expand_input (symbol table)
   - info address main
   - x/3i main disassembles
   - breakpoint set on expand_input
   - run: stopped at the breakpoint
   - bt: expand_input ... main
   - program output after continue: forty-two
   - inferior exited normally
   - attach: info threads lists thread 1 as current
   - attach: info sharedlibrary lists libc with its addresses
   - attach: backtrace has frame #0
   - attach: pc register read
   - detach reported
   - process still running after detach
   - core: no mismatch warning for the right executable
   - core: info files shows the core file and the executable still loaded
   - core: info threads lists thread 1 as current
   - core: backtrace has frame #0
   - no \
   - expression evaluator (print 6*7, print/x 255)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | gdb 14.2-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/gdb-14.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | gdb 14.2-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/gdb-14.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gdb 14.2-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/gdb-14.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gdb 14.2-r1 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/gdb-14.2-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gdb 14.2-r2 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/gdb-14.2-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gdb 14.2-r3 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/gdb-14.2-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gdb 14.2-r4 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/gdb-14.2-r4.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gdb 14.2-r5 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/gdb-14.2-r5.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gdb 14.2-r6 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/gdb-14.2-r6.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | gdb 14.2-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/gdb-14.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | gdb 14.2-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/gdb-14.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gdb 14.2-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/gdb-14.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gdb 14.2-r1 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/gdb-14.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gdb 14.2-r2 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/gdb-14.2-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gdb 14.2-r3 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/gdb-14.2-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gdb 14.2-r4 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/gdb-14.2-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gdb 14.2-r5 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/gdb-14.2-r5.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gdb 14.2-r6 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/gdb-14.2-r6.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **14.2**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gdb=<version>`), sources in `ported/gdb/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gdb`; port one with `scripts/port-update gdb`.

<details><summary>recipe.sh</summary>

```bash
# GNU debugger, running on the target. Version as in the QNX Everywhere 8.0.4r1 image.
VERSION=14.2
TARBALL=https://ftp.gnu.org/gnu/gdb/gdb-14.2.tar.xz
SHA256=2d4dd8061d8ded12b6c63f55e45344881e8226105f4d2a9b234040efa5ce7772
# Also linked at run time (found by scripts/gen-dependency-index): libiconv xxhash xz zstd
DEPS="gmp mpfr ncurses readline expat zlib libiconv xxhash xz zstd"
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-nls --with-system-readline --without-python --without-guile --disable-sim --with-expat --with-system-zlib --disable-werror )
# With Automake's silent rules, a bfd rule passes its "@echo" prefix to
# depcomp as the command ("@echo: command not found"); build verbosely.
do_build() { make -C "$B" -j"$(nproc)" V=1; }
# Patch 0001 is the aports patch without its two headers that are under a QNX
# commercial licence instead of the GPL (gdb/nto-share/dsmsgs.h and
# qnx_linkmap_note.h) and without the code built on them; the patch's own
# header lists every difference. Not in this build because of that:
#   - the "qnx" remote target (remote-nto.c): debugging a program on another
#     QNX machine through pdebug ("target qnx <device>", upload, download);
#   - the shared library list of a core file read from its QNT_LINK_MAP note.
#   - the program name of a core file, which the same note reader set. The
#     aports code takes a core file without that name for one of another
#     program and closes the executable; patch 0003 makes it keep the
#     executable given on the command line ("gdb <program> <core>").
# Kept: running and attaching to programs on the machine itself (nto-procfs),
# threads, registers, shared libraries of a live process. Core files open
# with the program named by the user; their libraries are found only as far
# as GDB's generic SVR4 lookup in the dumped memory gets.
# The QNX (nto) target code in the aports patch is guarded by __QNXTARGET__,
# which aports' APKBUILD defines on the command line.
CFLAGS_APPEND="-D__QNXTARGET__"
# Install gdb only (maybe-install-gdbserver does nothing here: gdbserver is
# not built for QNX). The top-level install also installs the
# libbfd, libopcodes and libctf that gdb builds for itself -- static archives
# and headers that are the binutils component's, which then had two owners.
do_install() { make -C "$B" DESTDIR="$STAGE" install-gdb maybe-install-gdbserver; }
# gdb's own include/ (md5.h, sha1.h) ahead of the staging tree's: libmd's
# staged md5.h otherwise hides include/md5.h and libiberty's md5.c fails on
# an undefined struct md5_ctx -- as for binutils.
CONF_ENV=( CPPFLAGS="-I$SRC_DIR/$NAME/include -D_QNX_SOURCE -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include"
  CFLAGS="-I$SRC_DIR/$NAME/include -D__QNXTARGET__ -D_QNX_SOURCE -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
