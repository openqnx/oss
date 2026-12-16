# libtheora 1.2.0

> Theora video codec library

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://downloads.xiph.org/releases/theora/libtheora-1.2.0.tar.xz |
| SHA-256 | `ebdf77a8f5c0a8f7a9e42323844fa09502b34eb1d1fece7b5f54da41fe2122ec` |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | [`libogg`](../libogg/) [`libvorbis`](../libvorbis/) |
| Run-time dependencies | [`libogg`](../libogg/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libtheora`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libtheora` (programs, shared libraries, run-time data) and `libtheora-dev` (headers, pkg-config/CMake files, static libraries; needs `libtheora`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libtheora`](https://openqnx.github.io/oss/package/x86_64/libtheora.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libtheora.html)) · [`libtheora-dev`](https://openqnx.github.io/oss/package/x86_64/libtheora-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libtheora-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libtheora` (dependencies come along); one version: `apk add libtheora=<version>` | `apk del libtheora` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libtheora` (dependencies first) | `oss-get remove libtheora` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libtheora-dev` the same way, by its own name (`apk add libtheora-dev`, `oss-get install libtheora-dev`, by hand with its own file and list `libtheora-dev.list`); remove it before `libtheora`, which it needs.

```sh
# on the QNX target, as root
apk add libtheora libtheora-dev
apk add qnx-test-libtheora && /usr/local/bin/qnx-port-tests/test_libtheora    # its on-target test, from tests-8.0.6-<arch>-l
apk del libtheora libtheora-dev qnx-test-libtheora
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libtheora.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libtheora.list
rm var/lib/manual/libtheora.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libtheora` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (2 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild libogg libvorbis
```

### 2. Get the upstream source

```bash
URL=https://downloads.xiph.org/releases/theora/libtheora-1.2.0.tar.xz
mkdir -p dist src/libtheora
curl -fL -o dist/$(basename $URL) $URL
echo "ebdf77a8f5c0a8f7a9e42323844fa09502b34eb1d1fece7b5f54da41fe2122ec  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/libtheora --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/libtheora && cd build/$QNX_ARCH/libtheora
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/libtheora/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --enable-shared \
    --disable-static \
    --disable-examples \
    --disable-spec \
    --disable-doc \
    --with-ogg="$STAGE$PREFIX" \
    --with-vorbis="$STAGE$PREFIX"
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libtheora`.

### 5. What it installs

18 files under `/usr/local`: 6 shared-library entries, 4 headers.

```
/usr/local/lib/libtheora.so
/usr/local/lib/libtheora.so.5
/usr/local/lib/libtheoradec.so
/usr/local/lib/libtheoradec.so.3
/usr/local/lib/libtheoraenc.so
/usr/local/lib/libtheoraenc.so.4
```

The complete list is `stage/<arch>/.manifest/libtheora` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libtheora
ls dists/8.0/*/ | grep '^libtheora-'
```

This writes `libtheora-<ver>-r0.tar.gz` (run time) and `libtheora-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libtheora
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libtheora-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libtheora-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libtheora`](../../tests/src/) links libtheora the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libtheora`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libtheora
/usr/local/bin/qnx-port-tests/test_libtheora
```

```
== libtheora ==
  ok   ...
PASS libtheora
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libtheora` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libtheora`](../../tests/src/) -- a program linked against libtheora the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - encoder allocated
   - three header packets
   - one data packet per frame
   - first frame is a keyframe
   - decoder accepts the headers
   - decoded stream info matches
   - comment tag survives
   - all frames decoded
   - decoded pictures match the source (luma MAE <= 3, chroma +-3)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libtheora 1.1.1-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/libtheora-1.1.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libtheora 1.1.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/libtheora-1.1.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libtheora 1.1.1-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/libtheora-1.1.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libtheora 1.2.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/libtheora-1.2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libtheora 1.2.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/libtheora-1.2.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libtheora 1.2.0-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/libtheora-1.2.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libtheora 1.1.1-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/libtheora-1.1.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libtheora 1.1.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/libtheora-1.1.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libtheora 1.1.1-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/libtheora-1.1.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libtheora 1.2.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/libtheora-1.2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libtheora 1.2.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/libtheora-1.2.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libtheora 1.2.0-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/libtheora-1.2.0-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.2.0**. Kept from earlier: `1.1.1` ([recipe and patches](versions/1.1.1/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libtheora=<version>`), sources in `ported/libtheora/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libtheora`; port one with `scripts/port-update libtheora`.

<details><summary>recipe.sh</summary>

```bash
VERSION=1.2.0
TARBALL=https://downloads.xiph.org/releases/theora/libtheora-1.2.0.tar.xz
SHA256=ebdf77a8f5c0a8f7a9e42323844fa09502b34eb1d1fece7b5f54da41fe2122ec
BUILDSYS=autotools
DEPS="libogg libvorbis"
CONF_ARGS_EXTRA=( --enable-shared --disable-static --disable-examples
                  --disable-spec --disable-doc
                  --with-ogg="$STAGE$PREFIX" --with-vorbis="$STAGE$PREFIX" )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
