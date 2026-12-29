# libconfuse 3.4

> Configuration file parser library

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/libconfuse/libconfuse/releases/download/v3.4/confuse-3.4.tar.gz |
| SHA-256 | `d98a793f4cafc1b3c18e2509ba54f6cb9ac6291b181bcda152dc987cb78f43ec` |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libconfuse`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libconfuse` (programs, shared libraries, run-time data) and `libconfuse-dev` (headers, pkg-config/CMake files, static libraries; needs `libconfuse`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libconfuse`](https://openqnx.github.io/oss/package/x86_64/libconfuse.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libconfuse.html)) · [`libconfuse-dev`](https://openqnx.github.io/oss/package/x86_64/libconfuse-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libconfuse-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libconfuse` (dependencies come along); one version: `apk add libconfuse=<version>` | `apk del libconfuse` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libconfuse` (dependencies first) | `oss-get remove libconfuse` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libconfuse-dev` the same way, by its own name (`apk add libconfuse-dev`, `oss-get install libconfuse-dev`, by hand with its own file and list `libconfuse-dev.list`); remove it before `libconfuse`, which it needs.

```sh
# on the QNX target, as root
apk add libconfuse libconfuse-dev
apk add qnx-test-libconfuse && /usr/local/bin/qnx-port-tests/test_libconfuse    # its on-target test, from tests-8.0.6-<arch>-l
apk del libconfuse libconfuse-dev qnx-test-libconfuse
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libconfuse.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libconfuse.list
rm var/lib/manual/libconfuse.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libconfuse` performs exactly the same steps (2–5) in one command.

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
URL=https://github.com/libconfuse/libconfuse/releases/download/v3.4/confuse-3.4.tar.gz
mkdir -p dist src/libconfuse
curl -fL -o dist/$(basename $URL) $URL
echo "d98a793f4cafc1b3c18e2509ba54f6cb9ac6291b181bcda152dc987cb78f43ec  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/libconfuse --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/libconfuse < ports/libconfuse/patches/0001-qnx-fmemopen-replacement.patch
```

**[`0001-qnx-fmemopen-replacement.patch`](patches/0001-qnx-fmemopen-replacement.patch)** — Read a configuration from memory through a temporary file on QNX.

> cfg_parse_buf() and included buffers are read through fmemopen(). The SDP has
> neither that nor funopen(), and the build stopped with "no fmemopen()
> replacement". Both callers only read, so a temporary file does the same, as in
> upstream's replacement for Windows.

Touches: `src/fmemopen.c`

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/libconfuse && cd build/$QNX_ARCH/libconfuse
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/libconfuse/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --enable-shared \
    --disable-static \
    --disable-nls \
    --disable-examples
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libconfuse: a parser for configuration files with sections, lists and typed values (bmon reads its configuration with it).
- The replacement for fmemopen() keeps a name of its own: a program that asks whether the system has fmemopen() must not find it in this library.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libconfuse`.

### 5. What it installs

8 files under `/usr/local`: 2 shared-library entries, 1 headers.

```
/usr/local/lib/libconfuse.so
/usr/local/lib/libconfuse.so.4
```

The complete list is `stage/<arch>/.manifest/libconfuse` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libconfuse
ls dists/8.0/*/ | grep '^libconfuse-'
```

This writes `libconfuse-<ver>-r0.tar.gz` (run time) and `libconfuse-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libconfuse
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libconfuse-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libconfuse-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libconfuse`](../../tests/src/) links libconfuse the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libconfuse`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libconfuse
/usr/local/bin/qnx-port-tests/test_libconfuse
```

```
== libconfuse ==
  ok   ...
PASS libconfuse
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libconfuse` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libconfuse`](../../tests/src/) -- a program linked against libconfuse the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`.

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libconfuse 3.4-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/libconfuse-3.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libconfuse 3.4-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/libconfuse-3.4-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.4**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libconfuse=<version>`), sources in `ported/libconfuse/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libconfuse`; port one with `scripts/port-update libconfuse`.

<details><summary>recipe.sh</summary>

```bash
# libconfuse: a parser for configuration files with sections, lists and
# typed values (bmon reads its configuration with it).
VERSION=3.4
TARBALL=https://github.com/libconfuse/libconfuse/releases/download/v3.4/confuse-3.4.tar.gz
SHA256=d98a793f4cafc1b3c18e2509ba54f6cb9ac6291b181bcda152dc987cb78f43ec
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --enable-shared --disable-static --disable-nls --disable-examples )
# The replacement for fmemopen() keeps a name of its own: a program that asks
# whether the system has fmemopen() must not find it in this library.
CFLAGS_APPEND="-Dfmemopen=cfg_fmemopen"
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
