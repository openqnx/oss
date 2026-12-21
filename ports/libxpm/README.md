# libxpm 3.5.20

> X PixMap (XPM) image format library for X11 clients

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://xorg.freedesktop.org/releases/individual/lib/libXpm-3.5.20.tar.xz |
| SHA-256 | `c064ead03e4dde78afdeb121fe0b644d25c550444cf903fbdc537f1a78f3ef74` |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | [`libx11`](../libx11/) [`libxext`](../libxext/) [`libxt`](../libxt/) [`xorgproto`](../xorgproto/) |
| Run-time dependencies | [`libx11`](../libx11/) [`libxext`](../libxext/) [`libxt`](../libxt/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libxpm`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libxpm` (programs, shared libraries, run-time data) and `libxpm-dev` (headers, pkg-config/CMake files, static libraries; needs `libxpm`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libxpm`](https://openqnx.github.io/oss/package/x86_64/libxpm.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libxpm.html)) · [`libxpm-dev`](https://openqnx.github.io/oss/package/x86_64/libxpm-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libxpm-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libxpm` (dependencies come along); one version: `apk add libxpm=<version>` | `apk del libxpm` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libxpm` (dependencies first) | `oss-get remove libxpm` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libxpm-dev` the same way, by its own name (`apk add libxpm-dev`, `oss-get install libxpm-dev`, by hand with its own file and list `libxpm-dev.list`); remove it before `libxpm`, which it needs.

```sh
# on the QNX target, as root
apk add libxpm libxpm-dev
apk add qnx-test-libxpm && /usr/local/bin/qnx-port-tests/test_libxpm    # its on-target test, from tests-8.0.6-<arch>-l
apk del libxpm libxpm-dev qnx-test-libxpm
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libxpm.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libxpm.list
rm var/lib/manual/libxpm.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libxpm` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild libx11 libxext libxt xorgproto
```

<details><summary>Full build chain (12)</summary>

[`libice`](../libice/) [`libsm`](../libsm/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxt`](../libxt/) [`pthread-stubs`](../pthread-stubs/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/)
</details>

### 2. Get the upstream source

```bash
URL=https://xorg.freedesktop.org/releases/individual/lib/libXpm-3.5.20.tar.xz
mkdir -p dist src/libxpm
curl -fL -o dist/$(basename $URL) $URL
echo "c064ead03e4dde78afdeb121fe0b644d25c550444cf903fbdc537f1a78f3ef74  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/libxpm --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/libxpm && cd build/$QNX_ARCH/libxpm
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
ac_cv_search_gettext=no \
$OLDPWD/src/libxpm/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --enable-shared \
    --disable-static \
    --disable-open-zfile \
    --disable-unit-tests
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libxpm: the X PixMap (XPM) image format library (libXpm) -- colour icons and pixmaps of X clients; libXaw's pixmap converter and xterm's icon need it.
- Release tarball, signed by the X.Org maintainer (libXpm-3.5.20.tar.xz.sig, key 3AB2 8523 2C46 AE43 D8E1 92F4 DAB0 F78E A6E7 E2D2, Good signature 2026-12-21).
- --disable-open-zfile: reading foo.xpm.gz/.Z runs gzip/uncompress through a pipe, at a path configure takes from the *build* machine (/usr/bin/gzip), which a QNX target need not have there. Plain .xpm files and in-memory data are unaffected (that is all X clients use). --disable-unit-tests: they need GLib's test framework and run on the build host. The programs cxpm and sxpm (convert/show an XPM) are built as usual.
- configure finds libintl (gettext) in staging and would link sxpm/cxpm to it for translated messages -- a run-time dependency nobody declared. Messages in English, no libintl: the library itself never used it.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libxpm`.

### 5. What it installs

50 files under `/usr/local`: 3 shared-library entries, 2 programs, 1 headers.

```
/usr/local/lib/libXpm.so
/usr/local/lib/libXpm.so.4
/usr/local/lib/libXpm.so.4.11.0
/usr/local/bin/cxpm
/usr/local/bin/sxpm
```

The complete list is `stage/<arch>/.manifest/libxpm` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libxpm
ls dists/8.0/*/ | grep '^libxpm-'
```

This writes `libxpm-<ver>-r0.tar.gz` (run time) and `libxpm-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libxpm
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libxpm-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libxpm-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libxpm`](../../tests/src/) links libxpm the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libxpm`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libxpm
/usr/local/bin/qnx-port-tests/test_libxpm
```

```
== libxpm ==
  ok   ...
PASS libxpm
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libxpm` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libxpm`](../../tests/src/) -- a program linked against libxpm the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - library and header versions agree
   - XpmGetErrorString(XpmFileInvalid)
   - XpmCreateXpmImageFromData
   - size 5x3
   - 3 colours, 2 chars per pixel
   - colour 0 is None (transparent)
   - colour 1 is #FF0000
   - colour 2 is blue
   - colour 1 key \"rr\"
   - pixel indices match row by row
   - hotspot 1,2
   - XpmCreateDataFromXpmImage
   - data header \"5 3 3 2 1 2\"
   - data round trip identical
   - XpmCreateBufferFromXpmImage
   - buffer starts with /* XPM */
   - buffer holds the header line
   - buffer round trip identical (with hotspot)
   - XpmWriteFileFromXpmImage
   - file round trip identical
   - garbage buffer -> XpmFileInvalid
   - missing file -> XpmOpenFailed

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxpm 3.5.20-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/libxpm-3.5.20-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libxpm 3.5.20-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/libxpm-3.5.20-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.5.20**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libxpm=<version>`), sources in `ported/libxpm/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libxpm`; port one with `scripts/port-update libxpm`.

<details><summary>recipe.sh</summary>

```bash
# libxpm: the X PixMap (XPM) image format library (libXpm) -- colour icons and
# pixmaps of X clients; libXaw's pixmap converter and xterm's icon need it.
VERSION=3.5.20
# Release tarball, signed by the X.Org maintainer (libXpm-3.5.20.tar.xz.sig,
# key 3AB2 8523 2C46 AE43 D8E1 92F4 DAB0 F78E A6E7 E2D2, Good signature 2026-12-21).
TARBALL=https://xorg.freedesktop.org/releases/individual/lib/libXpm-3.5.20.tar.xz
SHA256=c064ead03e4dde78afdeb121fe0b644d25c550444cf903fbdc537f1a78f3ef74
DEPS="libx11 libxext libxt xorgproto"
BUILDSYS=autotools
# --disable-open-zfile: reading foo.xpm.gz/.Z runs gzip/uncompress through a
# pipe, at a path configure takes from the *build* machine (/usr/bin/gzip),
# which a QNX target need not have there. Plain .xpm files and in-memory
# data are unaffected (that is all X clients use).
# --disable-unit-tests: they need GLib's test framework and run on the build host.
# The programs cxpm and sxpm (convert/show an XPM) are built as usual.
CONF_ARGS_EXTRA=( --enable-shared --disable-static --disable-open-zfile --disable-unit-tests )
# configure finds libintl (gettext) in staging and would link sxpm/cxpm to it
# for translated messages -- a run-time dependency nobody declared. Messages in
# English, no libintl: the library itself never used it.
CONF_ENV=( ac_cv_search_gettext=no )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
