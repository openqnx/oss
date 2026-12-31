# jemalloc 5.4.0

> jemalloc: scalable memory allocator (je_malloc, not a replacement of malloc)

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/jemalloc/jemalloc/releases/download/5.4.0/jemalloc-5.4.0.tar.bz2 |
| SHA-256 | `200776fac271093e7c2f21edd6d62657ecd2be578d9328633f2a86bfa6ef4f1d` |
| Build system | GNU Autotools |
| QNX patches | 2 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_jemalloc`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `jemalloc` (programs, shared libraries, run-time data) and `jemalloc-dev` (headers, pkg-config/CMake files, static libraries; needs `jemalloc`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`jemalloc`](https://openqnx.github.io/oss/package/x86_64/jemalloc.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/jemalloc.html)) · [`jemalloc-dev`](https://openqnx.github.io/oss/package/x86_64/jemalloc-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/jemalloc-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add jemalloc` (dependencies come along); one version: `apk add jemalloc=<version>` | `apk del jemalloc` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install jemalloc` (dependencies first) | `oss-get remove jemalloc` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`jemalloc-dev` the same way, by its own name (`apk add jemalloc-dev`, `oss-get install jemalloc-dev`, by hand with its own file and list `jemalloc-dev.list`); remove it before `jemalloc`, which it needs.

```sh
# on the QNX target, as root
apk add jemalloc jemalloc-dev
apk add qnx-test-jemalloc && /usr/local/bin/qnx-port-tests/test_jemalloc    # its on-target test, from tests-8.0.6-<arch>
apk del jemalloc jemalloc-dev qnx-test-jemalloc
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/jemalloc.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/jemalloc.list
rm var/lib/manual/jemalloc.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild jemalloc` performs exactly the same steps (2–5) in one command.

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
URL=https://github.com/jemalloc/jemalloc/releases/download/5.4.0/jemalloc-5.4.0.tar.bz2
mkdir -p dist src/jemalloc
curl -fL -o dist/$(basename $URL) $URL
echo "200776fac271093e7c2f21edd6d62657ecd2be578d9328633f2a86bfa6ef4f1d  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/jemalloc --strip-components=1
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/jemalloc < ports/jemalloc/patches/0001-configure-match-qnx-version.patch
patch -p1 -d src/jemalloc < ports/jemalloc/patches/0002-no-sys-syscall.patch
```

**[`0001-configure-match-qnx-version.patch`](patches/0001-configure-match-qnx-version.patch)** — Recognise QNX by its host name with the version (nto-qnx8.0.0)

> This is a change for QNX. configure has a case for QNX, but its pattern ends
> at "nto-qnx" and a QNX host triplet carries the version, so the case for
> unknown systems was taken. That one turns on compiler thread-local storage
> with the initial-exec model; a library with it cannot be loaded with dlopen().
> The QNX case uses pthread keys.

Touches: `configure.ac`, `configure` · Upstream status: Pending

**[`0002-no-sys-syscall.patch`](patches/0002-no-sys-syscall.patch)** — Do not include <sys/syscall.h> on QNX

> This is a change for QNX, which has no such header and no syscall(). jemalloc
> uses it to print messages and open files without entering the C library, and
> calls write(), open() and close() where the SYS_ numbers are not defined.

Touches: `include/jemalloc/internal/jemalloc_internal_decls.h` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/jemalloc; B=build/$QNX_ARCH/jemalloc; mkdir -p $B
```

```bash
do_build() { make -C "$B" -j"$(nproc)" CC_MM= build_lib; }
```

```bash
do_install() {
  make -C "$B" CC_MM= DESTDIR="$STAGE" install_bin install_include install_lib
  # jemalloc.sh preloads the library to replace malloc(), which the prefixed
  # library does not do; jeprof reads heap profiles, which are not built in.
  rm -f "$STAGE$PREFIX/bin/jemalloc.sh" "$STAGE$PREFIX/bin/jeprof"
  if [ -f "$S/doc/jemalloc.3" ]; then install -Dm644 "$S/doc/jemalloc.3" "$STAGE$PREFIX/share/man/man3/jemalloc.3"; fi
  install -Dm644 "$S/COPYING" "$STAGE$PREFIX/share/licenses/jemalloc/COPYING"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- jemalloc: a memory allocator made for programs with many threads and long run times, with statistics and controls (je_mallctl). It does not take the place of the system's malloc(): the functions carry the prefix je_ (je_malloc, je_free, je_mallctl), so a program uses jemalloc only where it calls it. For the same reason the C++ part is left out, which would replace operator new and delete of every program that links the library.
- A run test; QNX condition variables take CLOCK_MONOTONIC.
- CC_MM: no dependency files; qcc does not know -MM.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH jemalloc`.

### 5. What it installs

9 files under `/usr/local`: 2 shared-library entries, 1 programs, 1 headers.

```
/usr/local/lib/libjemalloc.so
/usr/local/lib/libjemalloc.so.2
/usr/local/bin/jemalloc-config
```

The complete list is `stage/<arch>/.manifest/jemalloc` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa jemalloc
ls dists/8.0/*/ | grep '^jemalloc-'
```

This writes `jemalloc-<ver>-r0.tar.gz` (run time) and `jemalloc-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add jemalloc
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/jemalloc-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/jemalloc-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_jemalloc`](../../tests/src/) links jemalloc the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-jemalloc`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-jemalloc
/usr/local/bin/qnx-port-tests/test_jemalloc
```

```
== jemalloc ==
  ok   ...
PASS jemalloc
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_jemalloc` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_jemalloc`](../../tests/src/) -- a program linked against jemalloc the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version 5.4.0
   - page size 4096
   - size classes: 1 -> 8, 100 -> 112, 5000 -> 5120
   - je_posix_memalign: 16 bytes to 2 MB
   - je_calloc: 1 MB of zeros after the block was used
   - je_realloc to 40 MB keeps the contents
   - stats.allocated drops by the 40 MB freed
   - 4 threads x 100000 blocks, freed by any thread
   - purge of all arenas
   - malloc() is still the system's

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | jemalloc 5.4.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/jemalloc-5.4.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | jemalloc 5.4.0-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/jemalloc-5.4.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | jemalloc 5.4.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/jemalloc-5.4.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | jemalloc 5.4.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/jemalloc-5.4.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.4.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add jemalloc=<version>`), sources in `ported/jemalloc/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates jemalloc`; port one with `scripts/port-update jemalloc`.

<details><summary>recipe.sh</summary>

```bash
# jemalloc: a memory allocator made for programs with many threads and long
# run times, with statistics and controls (je_mallctl).
#
# It does not take the place of the system's malloc(): the functions carry the
# prefix je_ (je_malloc, je_free, je_mallctl), so a program uses jemalloc only
# where it calls it. For the same reason the C++ part is left out, which would
# replace operator new and delete of every program that links the library.
VERSION=5.4.0
TARBALL=https://github.com/jemalloc/jemalloc/releases/download/5.4.0/jemalloc-5.4.0.tar.bz2
SHA256=200776fac271093e7c2f21edd6d62657ecd2be578d9328633f2a86bfa6ef4f1d
BUILDSYS=autotools
# A run test; QNX condition variables take CLOCK_MONOTONIC.
CONF_ENV=( je_cv_pthread_cond_timedwait_monotonic=yes )
CONF_ARGS_EXTRA=( --with-jemalloc-prefix=je_ --disable-cxx
  # Run tests again: pages are 4 KB, large ones 2 MB, addresses 48 bits.
  --with-lg-page=12 --with-lg-hugepage=21 --with-lg-vaddr=48
  # No sbrk() on QNX.
  --disable-dss )
# CC_MM: no dependency files; qcc does not know -MM.
do_build() { make -C "$B" -j"$(nproc)" CC_MM= build_lib; }
do_install() {
  make -C "$B" CC_MM= DESTDIR="$STAGE" install_bin install_include install_lib
  # jemalloc.sh preloads the library to replace malloc(), which the prefixed
  # library does not do; jeprof reads heap profiles, which are not built in.
  rm -f "$STAGE$PREFIX/bin/jemalloc.sh" "$STAGE$PREFIX/bin/jeprof"
  if [ -f "$S/doc/jemalloc.3" ]; then install -Dm644 "$S/doc/jemalloc.3" "$STAGE$PREFIX/share/man/man3/jemalloc.3"; fi
  install -Dm644 "$S/COPYING" "$STAGE$PREFIX/share/licenses/jemalloc/COPYING"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
