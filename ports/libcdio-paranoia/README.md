# libcdio-paranoia 2.0.2

> libcdio-paranoia: CD audio extraction with jitter and error correction (cdparanoia on libcdio)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/libcdio/libcdio-paranoia/releases/download/release-10.2%2B2.0.2/libcdio-paranoia-10.2%2B2.0.2.tar.bz2 |
| SHA-256 | `186892539dedd661276014d71318c8c8f97ecb1250a86625256abd4defbf0d0c` |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | [`libcdio`](../libcdio/) |
| Run-time dependencies | [`libcdio`](../libcdio/) [`libiconv`](../libiconv/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libcdio_paranoia`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libcdio-paranoia` (programs, shared libraries, run-time data) and `libcdio-paranoia-dev` (headers, pkg-config/CMake files, static libraries; needs `libcdio-paranoia`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libcdio-paranoia`](https://openqnx.github.io/oss/package/x86_64/libcdio-paranoia.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libcdio-paranoia.html)) · [`libcdio-paranoia-dev`](https://openqnx.github.io/oss/package/x86_64/libcdio-paranoia-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libcdio-paranoia-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libcdio-paranoia` (dependencies come along); one version: `apk add libcdio-paranoia=<version>` | `apk del libcdio-paranoia` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libcdio-paranoia` (dependencies first) | `oss-get remove libcdio-paranoia` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libcdio-paranoia-dev` the same way, by its own name (`apk add libcdio-paranoia-dev`, `oss-get install libcdio-paranoia-dev`, by hand with its own file and list `libcdio-paranoia-dev.list`); remove it before `libcdio-paranoia`, which it needs.

```sh
# on the QNX target, as root
apk add libcdio-paranoia libcdio-paranoia-dev
apk add qnx-test-libcdio-paranoia && /usr/local/bin/qnx-port-tests/test_libcdio_paranoia    # its on-target test, from tests-8.0.6-<arch>-l
apk del libcdio-paranoia libcdio-paranoia-dev qnx-test-libcdio-paranoia
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libcdio-paranoia.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libcdio-paranoia.list
rm var/lib/manual/libcdio-paranoia.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libcdio-paranoia` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild libcdio
```

<details><summary>Full build chain (2)</summary>

[`libcdio`](../libcdio/) [`libiconv`](../libiconv/)
</details>

### 2. Get the upstream source

```bash
URL=https://github.com/libcdio/libcdio-paranoia/releases/download/release-10.2%2B2.0.2/libcdio-paranoia-10.2%2B2.0.2.tar.bz2
mkdir -p dist src/libcdio-paranoia
curl -fL -o dist/$(basename $URL) $URL
echo "186892539dedd661276014d71318c8c8f97ecb1250a86625256abd4defbf0d0c  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/libcdio-paranoia --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/libcdio-paranoia && cd build/$QNX_ARCH/libcdio-paranoia
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
HELP2MAN=/bin/true \
ac_cv_path_HELP2MAN=/bin/true \
$OLDPWD/src/libcdio-paranoia/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --enable-shared \
    --disable-static \
    --disable-example-progs
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libcdio-paranoia: CD audio extraction (cdparanoia's jitter and error correction) on top of libcdio -- libcdio_cdda, libcdio_paranoia and the cd-paranoia program. mpv's cdda:// reader needs it. Upstream numbers releases "10.2+2.0.2": cdparanoia III 10.2, which the code derives from, plus libcdio-paranoia's own version. VERSION carries the second part (package versions cannot hold a "+"). On QNX it reads CD images (BIN/CUE, NRG) through libcdio's image drivers; there is no CD-ROM device driver for QNX in libcdio.
- The man page rule would run the freshly built tools through help2man, which a cross build cannot do: the tarball's pages are installed. (configure looks help2man up with AC_PATH_PROG, which keeps a preset value only through its cache variable.)

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libcdio-paranoia`.

### 5. What it installs

12 files under `/usr/local`: 4 shared-library entries, 1 programs, 3 headers.

```
/usr/local/lib/libcdio_cdda.so
/usr/local/lib/libcdio_cdda.so.2
/usr/local/lib/libcdio_paranoia.so
/usr/local/lib/libcdio_paranoia.so.2
/usr/local/bin/cd-paranoia
```

The complete list is `stage/<arch>/.manifest/libcdio-paranoia` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libcdio-paranoia
ls dists/8.0/*/ | grep '^libcdio-paranoia-'
```

This writes `libcdio-paranoia-<ver>-r0.tar.gz` (run time) and `libcdio-paranoia-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libcdio-paranoia
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libcdio-paranoia-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libcdio-paranoia-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libcdio_paranoia`](../../tests/src/) links libcdio-paranoia the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libcdio-paranoia`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libcdio-paranoia
/usr/local/bin/qnx-port-tests/test_libcdio_paranoia
```

```
== libcdio-paranoia ==
  ok   ...
PASS libcdio-paranoia
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libcdio_paranoia` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libcdio_paranoia`](../../tests/src/) -- a program linked against libcdio-paranoia the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - temporary directory
   - audio image written (500 sectors, CUE sheet with two tracks; track 2 starts at 00:04:00 = sector 300)
   - the image is identified as a CD-DA source
   - paranoia reader created
   - after a seek to sector 310 the reader returns sector 310
   - cd-paranoia -V names release 10.2

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libcdio-paranoia 2.0.2-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/libcdio-paranoia-2.0.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libcdio-paranoia 2.0.2-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libcdio-paranoia-2.0.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libcdio-paranoia 2.0.2-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/libcdio-paranoia-2.0.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libcdio-paranoia 2.0.2-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libcdio-paranoia-2.0.2-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.0.2**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libcdio-paranoia=<version>`), sources in `ported/libcdio-paranoia/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libcdio-paranoia`; port one with `scripts/port-update libcdio-paranoia`.

<details><summary>recipe.sh</summary>

```bash
# libcdio-paranoia: CD audio extraction (cdparanoia's jitter and error
# correction) on top of libcdio -- libcdio_cdda, libcdio_paranoia and the
# cd-paranoia program. mpv's cdda:// reader needs it.
# Upstream numbers releases "10.2+2.0.2": cdparanoia III 10.2, which the
# code derives from, plus libcdio-paranoia's own version. VERSION carries
# the second part (package versions cannot hold a "+").
# On QNX it reads CD images (BIN/CUE, NRG) through libcdio's image drivers;
# there is no CD-ROM device driver for QNX in libcdio.
VERSION=2.0.2
TARBALL=https://github.com/libcdio/libcdio-paranoia/releases/download/release-10.2%2B2.0.2/libcdio-paranoia-10.2%2B2.0.2.tar.bz2
SHA256=186892539dedd661276014d71318c8c8f97ecb1250a86625256abd4defbf0d0c
DEPS="libcdio"
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --enable-shared --disable-static --disable-example-progs )
# The man page rule would run the freshly built tools through help2man,
# which a cross build cannot do: the tarball's pages are installed.
# (configure looks help2man up with AC_PATH_PROG, which keeps a preset
# value only through its cache variable.)
CONF_ENV=( HELP2MAN=/bin/true ac_cv_path_HELP2MAN=/bin/true )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
