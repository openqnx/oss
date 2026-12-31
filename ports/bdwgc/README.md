# bdwgc 8.2.12

> bdwgc: Boehm-Demers-Weiser conservative garbage collector for C and C++

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/ivmai/bdwgc/releases/download/v8.2.12/gc-8.2.12.tar.gz |
| SHA-256 | `42e5194ad06ab6ffb806c83eb99c03462b495d979cda782f3c72c08af833cd4e` |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_bdwgc`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `bdwgc` (programs, shared libraries, run-time data) and `bdwgc-dev` (headers, pkg-config/CMake files, static libraries; needs `bdwgc`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`bdwgc`](https://openqnx.github.io/oss/package/x86_64/bdwgc.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/bdwgc.html)) · [`bdwgc-dev`](https://openqnx.github.io/oss/package/x86_64/bdwgc-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/bdwgc-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add bdwgc` (dependencies come along); one version: `apk add bdwgc=<version>` | `apk del bdwgc` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install bdwgc` (dependencies first) | `oss-get remove bdwgc` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`bdwgc-dev` the same way, by its own name (`apk add bdwgc-dev`, `oss-get install bdwgc-dev`, by hand with its own file and list `bdwgc-dev.list`); remove it before `bdwgc`, which it needs.

```sh
# on the QNX target, as root
apk add bdwgc bdwgc-dev
apk add qnx-test-bdwgc && /usr/local/bin/qnx-port-tests/test_bdwgc    # its on-target test, from tests-8.0.6-<arch>
apk del bdwgc bdwgc-dev qnx-test-bdwgc
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/bdwgc.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/bdwgc.list
rm var/lib/manual/bdwgc.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild bdwgc` performs exactly the same steps (2–5) in one command.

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
URL=https://github.com/ivmai/bdwgc/releases/download/v8.2.12/gc-8.2.12.tar.gz
mkdir -p dist src/bdwgc
curl -fL -o dist/$(basename $URL) $URL
echo "42e5194ad06ab6ffb806c83eb99c03462b495d979cda782f3c72c08af833cd4e  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/bdwgc --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/bdwgc < ports/bdwgc/patches/0001-qnx-x86_64-aarch64.patch
```

**[`0001-qnx-x86_64-aarch64.patch`](patches/0001-qnx-x86_64-aarch64.patch)** — Support QNX on x86_64 and aarch64

> This is a change for QNX. The collector took every QNX system for a 32-bit
> x86 one and stopped at "The collector has not been ported to this
> machine/OS combination". Give x86_64 and aarch64 a QNX part:
>
> - the stack of the main thread ends at its local storage (__tls());
> - static data, that of shared libraries included, is found with
>   dl_iterate_phdr(), which QNX declares in <sys/link.h>;
> - there is no getcontext(); the compiler's __builtin_unwind_init() saves the
>   registers;
> - memory comes from anonymous mmap(), not from /dev/zero;
> - the calls of a Unix system (open(), fcntl(), signals) are there.
>
> Threads are not part of it.

Touches: `include/private/gcconfig.h`, `os_dep.c`, `dyn_load.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/bdwgc; B=build/$QNX_ARCH/bdwgc; mkdir -p $B
```

```bash
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  # The license is a section of the README; no file of its own is shipped.
  install -Dm644 "$S/README.md" "$STAGE$PREFIX/share/licenses/bdwgc/README.md"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- bdwgc: the Boehm-Demers-Weiser garbage collector, a malloc() for C and C++ whose memory is freed by itself once nothing points to it (GC_MALLOC). w3m uses it. For programs with one thread: patch 0001 brings the collector to QNX on x86_64 and aarch64 without support for threads.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH bdwgc`.

### 5. What it installs

29 files under `/usr/local`: 8 shared-library entries, 19 headers.

```
/usr/local/lib/libcord.so
/usr/local/lib/libcord.so.6
/usr/local/lib/libgc.so
/usr/local/lib/libgc.so.6
/usr/local/lib/libgccpp.so
/usr/local/lib/libgccpp.so.6
/usr/local/lib/libgctba.so
/usr/local/lib/libgctba.so.6
```

The complete list is `stage/<arch>/.manifest/bdwgc` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa bdwgc
ls dists/8.0/*/ | grep '^bdwgc-'
```

This writes `bdwgc-<ver>-r0.tar.gz` (run time) and `bdwgc-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add bdwgc
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/bdwgc-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/bdwgc-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_bdwgc`](../../tests/src/) links bdwgc the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-bdwgc`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-bdwgc
/usr/local/bin/qnx-port-tests/test_bdwgc
```

```
== bdwgc ==
  ok   ...
PASS bdwgc
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_bdwgc` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_bdwgc`](../../tests/src/) -- a program linked against bdwgc the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version 8.2
   - collections happened by themselves
   - a list held from the stack
   - a list held from a static variable
   - a list held from an uncollectable block
   - 400 MB of garbage in a heap below 100 MB
   - finalizers of unreachable objects
   - GC_STRDUP, GC_REALLOC
   - GC_base of an inner pointer

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bdwgc 8.2.12-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/bdwgc-8.2.12-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bdwgc 8.2.12-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/bdwgc-8.2.12-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bdwgc 8.2.12-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/bdwgc-8.2.12-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bdwgc 8.2.12-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/bdwgc-8.2.12-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **8.2.12**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add bdwgc=<version>`), sources in `ported/bdwgc/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates bdwgc`; port one with `scripts/port-update bdwgc`.

<details><summary>recipe.sh</summary>

```bash
# bdwgc: the Boehm-Demers-Weiser garbage collector, a malloc() for C and C++
# whose memory is freed by itself once nothing points to it (GC_MALLOC). w3m
# uses it. For programs with one thread: patch 0001 brings the collector to
# QNX on x86_64 and aarch64 without support for threads.
VERSION=8.2.12
TARBALL=https://github.com/ivmai/bdwgc/releases/download/v8.2.12/gc-8.2.12.tar.gz
SHA256=42e5194ad06ab6ffb806c83eb99c03462b495d979cda782f3c72c08af833cd4e
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-threads --enable-mmap --enable-munmap --enable-cplusplus
  --disable-static --disable-docs --with-libatomic-ops=none )
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  # The license is a section of the README; no file of its own is shipped.
  install -Dm644 "$S/README.md" "$STAGE$PREFIX/share/licenses/bdwgc/README.md"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
