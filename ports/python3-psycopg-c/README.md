# python3-psycopg-c 3.3.11

> C implementation of psycopg 3, the PostgreSQL adapter for Python (faster, same API)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/e9/50/de1b12fde6a4998f1e381f5f769126ca2e44d6089c62b6021d9b7bd8a8b8/psycopg_c-3.3.11.tar.gz |
| SHA-256 | `9a651728d6e1008bb70a509062cdf5d520bd4c75c00f2117efa9c37a10582f16` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`python3`](../python3/) [`postgresql`](../postgresql/) |
| Run-time dependencies | [`postgresql`](../postgresql/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_psycopg_c`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-psycopg-c`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-psycopg-c`](https://openqnx.github.io/oss/package/x86_64/python3-psycopg-c.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-psycopg-c.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-psycopg-c` (dependencies come along); one version: `apk add python3-psycopg-c=<version>` | `apk del python3-psycopg-c` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-psycopg-c` (dependencies first) | `oss-get remove python3-psycopg-c` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-psycopg-c && /usr/local/bin/qnx-port-tests/test_python3_psycopg_c    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-psycopg-c qnx-test-python3-psycopg-c
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-psycopg-c.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-psycopg-c.list
rm var/lib/manual/python3-psycopg-c.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-psycopg-c` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (21 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 postgresql
```

<details><summary>Full build chain (21)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`icu`](../icu/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`libuuid`](../libuuid/) [`libxml2`](../libxml2/) [`libxslt`](../libxslt/) [`lz4`](../lz4/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`postgresql`](../postgresql/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/e9/50/de1b12fde6a4998f1e381f5f769126ca2e44d6089c62b6021d9b7bd8a8b8/psycopg_c-3.3.11.tar.gz
mkdir -p dist src/python3-psycopg-c
curl -fL -o dist/$(basename $URL) $URL
echo "9a651728d6e1008bb70a509062cdf5d520bd4c75c00f2117efa9c37a10582f16  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-psycopg-c --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-psycopg-c < ports/python3-psycopg-c/patches/0001-qnx-endian.patch
```

**[`0001-qnx-endian.patch`](patches/0001-qnx-endian.patch)** — Take htobe16() and the other byte order functions from <net/netbyte.h> on QNX

> QNX has no <endian.h>: the build stopped at "platform not supported" in
> the portable endian block. QNX declares htobe16/32/64(), be16/32/64toh()
> and the little-endian ones in <net/netbyte.h>; include it on QNX, as the
> block already does <libkern/OSByteOrder.h> on macOS. The generated
> _psycopg.c is the file compiled; endian.pxd, which it comes from, gets the
> same change.

Touches: `psycopg_c/_psycopg.c`, `psycopg_c/_psycopg/endian.pxd` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-psycopg-c; B=build/$QNX_ARCH/python3-psycopg-c; mkdir -p $B
```

```bash
do_configure() { qnx_py_venv "setuptools==84.1.0" "wheel>=0.37"; }
```

```bash
do_build() {
  rm -rf "$S/build" "$B/pgc" && mkdir -p "$B/pgc" && \
  printf '#!/bin/sh\ncase "$1" in\n  --includedir) echo "%s" ;;\n  --libdir) echo "%s" ;;\n  *) echo "pg_config (build-time stand-in): $1 not supported" >&2; exit 1 ;;\nesac\n' \
    "$STAGE$PREFIX/include" "$STAGE$PREFIX/lib" > "$B/pgc/pg_config" && chmod 755 "$B/pgc/pg_config" && \
  PATH="$B/pgc:$PATH" CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV" \
  LDFLAGS="-L$STAGE$PREFIX/lib" qnx_py_wheel
}
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- psycopg-c: the C implementation of psycopg 3 (the optional "c" distribution). Same API as python3-psycopg, which it speeds up: psycopg imports psycopg_c when it is installed (psycopg.pq.__impl__ == "c") and falls back to its pure-Python implementation otherwise. Two extension modules (psycopg_c._psycopg, psycopg_c.pq) linked with libpq; the source distribution carries the C files Cython generated, so no Cython is needed. Cross compiled like cffi (scripts/lib/pywheel.sh). Its build backend asks pg_config for libpq's include and library directories: a small pg_config in the build directory answers with the staged postgresql component (the real one is a QNX program). Patch 0001: QNX has no <endian.h>.
- psycopg_c is imported by psycopg, which must be the same version.
- The build backend pins setuptools to this exact version.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-psycopg-c`.

### 5. What it installs

17 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-psycopg-c` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-psycopg-c
ls dists/8.0/*/ | grep '^python3-psycopg-c-'
```

This writes `python3-psycopg-c-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-psycopg-c
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-psycopg-c-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-psycopg-c-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_psycopg_c`](../../tests/src/) links python3-psycopg-c the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-psycopg-c`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-psycopg-c
/usr/local/bin/qnx-port-tests/test_python3_psycopg_c
```

```
== python3-psycopg-c ==
  ok   ...
PASS python3-psycopg-c
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_psycopg_c` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_psycopg_c`](../../tests/src/) -- a program linked against python3-psycopg-c the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`.

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-psycopg-c 3.3.10-r0 | ✅ PASS | 2026-12-13 | [log](../../tests/logs/8.0.6/aarch64le/python3-psycopg-c-3.3.10-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-psycopg-c 3.3.11-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-psycopg-c-3.3.11-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-psycopg-c 3.3.11-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/python3-psycopg-c-3.3.11-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-psycopg-c 3.3.10-r0 | ✅ PASS | 2026-12-13 | [log](../../tests/logs/8.0.6/x86_64/python3-psycopg-c-3.3.10-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-psycopg-c 3.3.11-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/python3-psycopg-c-3.3.11-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-psycopg-c 3.3.11-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/python3-psycopg-c-3.3.11-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.3.11**. Kept from earlier: `3.3.10` ([recipe and patches](versions/3.3.10/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-psycopg-c=<version>`), sources in `ported/python3-psycopg-c/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-psycopg-c`; port one with `scripts/port-update python3-psycopg-c`.

<details><summary>recipe.sh</summary>

```bash
# psycopg-c: the C implementation of psycopg 3 (the optional "c"
# distribution). Same API as python3-psycopg, which it speeds up: psycopg
# imports psycopg_c when it is installed (psycopg.pq.__impl__ == "c") and
# falls back to its pure-Python implementation otherwise. Two extension
# modules (psycopg_c._psycopg, psycopg_c.pq) linked with libpq; the source
# distribution carries the C files Cython generated, so no Cython is needed.
# Cross compiled like cffi (scripts/lib/pywheel.sh). Its build backend asks
# pg_config for libpq's include and library directories: a small pg_config
# in the build directory answers with the staged postgresql component (the
# real one is a QNX program). Patch 0001: QNX has no <endian.h>.
VERSION=3.3.11
TARBALL=https://files.pythonhosted.org/packages/e9/50/de1b12fde6a4998f1e381f5f769126ca2e44d6089c62b6021d9b7bd8a8b8/psycopg_c-3.3.11.tar.gz
SHA256=9a651728d6e1008bb70a509062cdf5d520bd4c75c00f2117efa9c37a10582f16
DEPS="python3 postgresql"
# psycopg_c is imported by psycopg, which must be the same version.
RUNTIME_DEPS="python3 python3-psycopg"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# The build backend pins setuptools to this exact version.
do_configure() { qnx_py_venv "setuptools==84.1.0" "wheel>=0.37"; }
do_build() {
  rm -rf "$S/build" "$B/pgc" && mkdir -p "$B/pgc" && \
  printf '#!/bin/sh\ncase "$1" in\n  --includedir) echo "%s" ;;\n  --libdir) echo "%s" ;;\n  *) echo "pg_config (build-time stand-in): $1 not supported" >&2; exit 1 ;;\nesac\n' \
    "$STAGE$PREFIX/include" "$STAGE$PREFIX/lib" > "$B/pgc/pg_config" && chmod 755 "$B/pgc/pg_config" && \
  PATH="$B/pgc:$PATH" CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV" \
  LDFLAGS="-L$STAGE$PREFIX/lib" qnx_py_wheel
}
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
