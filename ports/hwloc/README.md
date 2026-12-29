# hwloc 2.16.0

> Topology of processors, caches and memory (lstopo, hwloc-bind) and its library

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://download.open-mpi.org/release/hwloc/v2.16/hwloc-2.16.0.tar.gz |
| SHA-256 | `8afabbec61f25ec0e36a4905803b94aa8e893337bf01195878bdc661729bc928` |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_hwloc`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `hwloc` (programs, shared libraries, run-time data) and `hwloc-dev` (headers, pkg-config/CMake files, static libraries; needs `hwloc`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`hwloc`](https://openqnx.github.io/oss/package/x86_64/hwloc.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/hwloc.html)) · [`hwloc-dev`](https://openqnx.github.io/oss/package/x86_64/hwloc-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/hwloc-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add hwloc` (dependencies come along); one version: `apk add hwloc=<version>` | `apk del hwloc` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install hwloc` (dependencies first) | `oss-get remove hwloc` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`hwloc-dev` the same way, by its own name (`apk add hwloc-dev`, `oss-get install hwloc-dev`, by hand with its own file and list `hwloc-dev.list`); remove it before `hwloc`, which it needs.

```sh
# on the QNX target, as root
apk add hwloc hwloc-dev
apk add qnx-test-hwloc && /usr/local/bin/qnx-port-tests/test_hwloc    # its on-target test, from tests-8.0.6-<arch>
apk del hwloc hwloc-dev qnx-test-hwloc
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/hwloc.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/hwloc.list
rm var/lib/manual/hwloc.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild hwloc` performs exactly the same steps (2–5) in one command.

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
URL=https://download.open-mpi.org/release/hwloc/v2.16/hwloc-2.16.0.tar.gz
mkdir -p dist src/hwloc
curl -fL -o dist/$(basename $URL) $URL
echo "8afabbec61f25ec0e36a4905803b94aa8e893337bf01195878bdc661729bc928  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/hwloc --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/hwloc < ports/hwloc/patches/0001-qnx-backend.patch
```

**[`0001-qnx-backend.patch`](patches/0001-qnx-backend.patch)** — Add a QNX backend: processors, memory, caches and thread binding.

> hwloc has no support for QNX: configure warns and pauses, one processor is
> assumed when binding is missing, and nothing can be bound. The new backend
> reads the system page (number of processors, "ram" ranges, and on aarch64 the
> model and the first-level caches) and binds threads with the runmask of
> ThreadCtl(). With binding in place hwloc's own x86 backend finds packages,
> cores and all caches through the CPUID instruction.
>
> - Binding applies to the calling thread and to what it starts afterwards,
>   which is what hwloc-bind needs. There is no process-wide runmask on QNX.
> - On aarch64 the outer caches are not shown: the system page does not say
>   which processors share them.

Touches: `config/hwloc.m4`, `hwloc/Makefile.am`, `hwloc/bind.c`, `hwloc/topology-qnx.c`, `include/hwloc/rename.h`, `include/private/internal-components.h` …

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/hwloc; B=build/$QNX_ARCH/hwloc; mkdir -p $B
```

```bash
do_patch() {
  cd "$SRCROOT" && sed -i 's/for curses in ncurses curses$/for curses in/' config/hwloc_internal.m4 && \
  autoreconf -fi
}
```

```bash
do_install() {
  make -C "$B" DESTDIR="$STAGE" install || return 1
  # hwloc-ps lists processes from Linux's /proc files; the other two collect
  # data for hwloc's developers.
  rm -rf "$STAGE$PREFIX/share/hwloc/hwloc-ps.www"
  rm -f "$STAGE$PREFIX/bin/"{hwloc-ps,hwloc-gather-cpuid,hwloc-compress-dir} \
        "$STAGE$PREFIX/share/man/man1/"{hwloc-ps,hwloc-gather-cpuid,hwloc-compress-dir}.1
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- hwloc: shows how processors, cores, caches and memory of the machine are laid out (lstopo-no-graphics, hwloc-info), and runs a program on chosen processors (hwloc-bind core:1 -- program). libhwloc does the same for programs. The release archive, not the git tag: the tag still calls itself 2.16.0rc2-git.
- Text output only. Its device discovery reads Linux's sysfs or vendor libraries that QNX does not have, so it is switched off (--disable-io).
- Without a curses library lstopo prints plain text; the colours are not worth linking one.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH hwloc`.

### 5. What it installs

534 files under `/usr/local`: 2 shared-library entries, 10 programs, 23 headers.

```
/usr/local/lib/libhwloc.so
/usr/local/lib/libhwloc.so.25
/usr/local/bin/hwloc-annotate
/usr/local/bin/hwloc-bind
/usr/local/bin/hwloc-calc
/usr/local/bin/hwloc-diff
/usr/local/bin/hwloc-distrib
/usr/local/bin/hwloc-info
/usr/local/bin/hwloc-ls
/usr/local/bin/hwloc-patch
/usr/local/bin/lstopo
/usr/local/bin/lstopo-no-graphics
```

The complete list is `stage/<arch>/.manifest/hwloc` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa hwloc
ls dists/8.0/*/ | grep '^hwloc-'
```

This writes `hwloc-<ver>-r0.tar.gz` (run time) and `hwloc-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add hwloc
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/hwloc-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/hwloc-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_hwloc`](../../tests/src/) links hwloc the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-hwloc`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-hwloc
/usr/local/bin/qnx-port-tests/test_hwloc
```

```
== hwloc ==
  ok   ...
PASS hwloc
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_hwloc` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_hwloc`](../../tests/src/) -- a program linked against hwloc the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version
   - lstopo
   - … processors
   - first-level cache
   - memory
   - bound to each processor in turn
   - cpuset arithmetic
   - XML written and read
   - synthetic topology: 8 cores

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | hwloc 2.16.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/hwloc-2.16.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | hwloc 2.16.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/hwloc-2.16.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.16.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add hwloc=<version>`), sources in `ported/hwloc/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates hwloc`; port one with `scripts/port-update hwloc`.

<details><summary>recipe.sh</summary>

```bash
# hwloc: shows how processors, cores, caches and memory of the machine are
# laid out (lstopo-no-graphics, hwloc-info), and runs a program on chosen
# processors (hwloc-bind core:1 -- program). libhwloc does the same for
# programs.
# The release archive, not the git tag: the tag still calls itself 2.16.0rc2-git.
VERSION=2.16.0
TARBALL=https://download.open-mpi.org/release/hwloc/v2.16/hwloc-2.16.0.tar.gz
SHA256=8afabbec61f25ec0e36a4905803b94aa8e893337bf01195878bdc661729bc928
BUILDSYS=autotools
# Text output only. Its device discovery reads Linux's sysfs or vendor
# libraries that QNX does not have, so it is switched off (--disable-io).
CONF_ARGS_EXTRA=(--disable-static --disable-cairo --disable-libxml2 --disable-io
  --disable-plugins --disable-doxygen --disable-readme --without-x)
CONF_ENV=( ac_cv_header_X11_Xlib_h=no )
# Without a curses library lstopo prints plain text; the colours are not worth
# linking one.
do_patch() {
  cd "$SRCROOT" && sed -i 's/for curses in ncurses curses$/for curses in/' config/hwloc_internal.m4 && \
  autoreconf -fi
}
do_install() {
  make -C "$B" DESTDIR="$STAGE" install || return 1
  # hwloc-ps lists processes from Linux's /proc files; the other two collect
  # data for hwloc's developers.
  rm -rf "$STAGE$PREFIX/share/hwloc/hwloc-ps.www"
  rm -f "$STAGE$PREFIX/bin/"{hwloc-ps,hwloc-gather-cpuid,hwloc-compress-dir} \
        "$STAGE$PREFIX/share/man/man1/"{hwloc-ps,hwloc-gather-cpuid,hwloc-compress-dir}.1
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
