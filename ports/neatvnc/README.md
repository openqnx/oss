# neatvnc 1.0.4

> VNC server library: Tight, ZRLE, JPEG, TLS, WebSocket

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/any1/neatvnc.git (tag `v1.0.4`) |
| Build system | Meson |
| QNX patches | 3 |
| Build dependencies | [`aml`](../aml/) [`pixman`](../pixman/) [`zlib`](../zlib/) [`libjpeg-turbo`](../libjpeg-turbo/) [`gnutls`](../gnutls/) [`nettle`](../nettle/) [`gmp`](../gmp/) [`libdrm-headers`](../libdrm-headers/) |
| Run-time dependencies | [`aml`](../aml/) [`gmp`](../gmp/) [`gnutls`](../gnutls/) [`libjpeg-turbo`](../libjpeg-turbo/) [`nettle`](../nettle/) [`pixman`](../pixman/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_neatvnc`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `neatvnc` (programs, shared libraries, run-time data) and `neatvnc-dev` (headers, pkg-config/CMake files, static libraries; needs `neatvnc`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`neatvnc`](https://openqnx.github.io/oss/package/x86_64/neatvnc.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/neatvnc.html)) · [`neatvnc-dev`](https://openqnx.github.io/oss/package/x86_64/neatvnc-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/neatvnc-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add neatvnc` (dependencies come along); one version: `apk add neatvnc=<version>` | `apk del neatvnc` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install neatvnc` (dependencies first) | `oss-get remove neatvnc` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`neatvnc-dev` the same way, by its own name (`apk add neatvnc-dev`, `oss-get install neatvnc-dev`, by hand with its own file and list `neatvnc-dev.list`); remove it before `neatvnc`, which it needs.

```sh
# on the QNX target, as root
apk add neatvnc neatvnc-dev
apk add qnx-test-neatvnc && /usr/local/bin/qnx-port-tests/test_neatvnc    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del neatvnc neatvnc-dev qnx-test-neatvnc
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/neatvnc.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/neatvnc.list
rm var/lib/manual/neatvnc.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild neatvnc` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (17 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild aml pixman zlib libjpeg-turbo gnutls nettle gmp libdrm-headers
```

<details><summary>Full build chain (17)</summary>

[`aml`](../aml/) [`brotli`](../brotli/) [`gettext`](../gettext/) [`gmp`](../gmp/) [`gnutls`](../gnutls/) [`libdrm-headers`](../libdrm-headers/) [`libiconv`](../libiconv/) [`libidn2`](../libidn2/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libtasn1`](../libtasn1/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`nettle`](../nettle/) [`pixman`](../pixman/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v1.0.4 --recurse-submodules --shallow-submodules \
    https://github.com/any1/neatvnc.git src/neatvnc
```

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/neatvnc < ports/neatvnc/patches/0001-qnx-random-dev-urandom.patch
patch -p1 -d src/neatvnc < ports/neatvnc/patches/0002-qnx-min-max-iov-max.patch
patch -p1 -d src/neatvnc < ports/neatvnc/patches/0003-nettle-4.patch
```

**[`0001-qnx-random-dev-urandom.patch`](patches/0001-qnx-random-dev-urandom.patch)** — crypto: read /dev/urandom on QNX

> QNX has neither getrandom() nor arc4random_buf(), so the configure step
> stopped with "No random generator available" as soon as the nettle-based
> authentication was enabled. On QNX crypto_random() now reads /dev/urandom,
> which the system's random service provides.

Touches: `meson.build`, `src/crypto/random.c` · Upstream status: QNX-specific

**[`0002-qnx-min-max-iov-max.patch`](patches/0002-qnx-min-max-iov-max.patch)** — QNX: MIN(), MAX() and IOV_MAX

> The sources take MIN() and MAX() from <sys/param.h> and IOV_MAX from
> <limits.h>. QNX's <sys/param.h> does not define the two macros, and its
> <limits.h> leaves IOV_MAX undefined. include/qnx-compat.h supplies them
> (IOV_MAX as _XOPEN_IOV_MAX, the count every system accepts) and is included
> ahead of every source file on QNX only.

Touches: `meson.build`, `include/qnx-compat.h` · Upstream status: QNX-specific

**[`0003-nettle-4.patch`](patches/0003-nettle-4.patch)** — crypto: build and work with Nettle 4.

> Nettle 4.0 changed three interfaces the Nettle crypto backend uses:
>
> - The *_digest functions lost their length argument and always write the
>   whole digest.  hash.c called them through a pointer cast to the old
>   three-argument type, which still compiles and then passes the length where
>   the destination is expected.  Call them with two arguments and copy the
>   requested prefix (the RSA-AES security types take the first 16 bytes of a
>   SHA-1 as the AES-128 key).  cipher.c: the EAX tag calls
>   (nettle_eax_aes128_digest, EAX_DIGEST) take no length either; the tag is
>   16 bytes as before.
> - <nettle/sha.h> is gone; SHA-256 has been declared in <nettle/sha2.h> since
>   Nettle 2.6.
> - base16_decode_update() now reads *dst_length as the size of the
>   destination and fails when it is too small; key.c passed 0, so the
>   Diffie-Hellman prime would not be decoded and the assert after it fails.
>   Pass the buffer size, which older versions ignore on input.
>
> The old calls are kept for Nettle 3 by <nettle/version.h>.

Touches: `src/crypto/nettle/cipher.c`, `src/crypto/nettle/hash.c`, `src/crypto/nettle/key.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/neatvnc src/neatvnc \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Djpeg=enabled \
      -Dtls=enabled \
      -Dnettle=enabled \
      -Dgbm=disabled \
      -Dh264=disabled \
      "-Ddrm_include_path=$STAGE$PREFIX/include/libdrm-uapi" \
      -Dtests=false \
      -Dexamples=false \
      -Dbenchmarks=false
ninja -C build/$QNX_ARCH/neatvnc
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/neatvnc install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- neatvnc: a VNC (RFB) server library: Tight, ZRLE, Raw and JPEG-based encodings done in a thread pool, damage tracking, TLS (VeNCrypt) and RSA-AES authentication, WebSocket transport. wayvnc is built on it.
- - jpeg, tls, nettle: on (Tight JPEG, VeNCrypt, RSA-AES and Apple DH); - gbm and h264 off: both need GPU buffers (GBM, a hardware or FFmpeg VAAPI encoder); the frame buffers here are CPU memory; - drm_include_path: only drm_fourcc.h is needed (pixel format codes), taken from libdrm-headers instead of asking pkg-config for a libdrm library.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH neatvnc`.

### 5. What it installs

6 files under `/usr/local`: 3 shared-library entries, 1 headers.

```
/usr/local/lib/libneatvnc.so
/usr/local/lib/libneatvnc.so.1
/usr/local/lib/libneatvnc.so.1.0.4
```

The complete list is `stage/<arch>/.manifest/neatvnc` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa neatvnc
ls dists/8.0/*/ | grep '^neatvnc-'
```

This writes `neatvnc-<ver>-r0.tar.gz` (run time) and `neatvnc-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add neatvnc
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/neatvnc-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/neatvnc-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_neatvnc`](../../tests/src/) links neatvnc the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-neatvnc`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-neatvnc
/usr/local/bin/qnx-port-tests/test_neatvnc
```

```
== neatvnc ==
  ok   ...
PASS neatvnc
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_neatvnc` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_neatvnc`](../../tests/src/) -- a program linked against neatvnc the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - tjCompress2 is libturbojpeg's
   - thread pool for the encoders
   - nvnc_new
   - listening on 127.0.0.1
   - built with TLS and RSA-AES authentication
   - display
   - 256x128 XRGB frame
   - raw: the image, exactly
   - desktop name reaches the client
   - Tight, lossless: the image, exactly
   - ZRLE: the image, exactly
   - Tight+JPEG: within JPEG error
   - four clients seen by the server
   - pointer event at 37,21 reached the server
   - key 'a' reached the server

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | neatvnc 1.0.4-r0 | ✅ PASS | 2026-12-02 | [log](../../tests/logs/8.0.6/aarch64le/neatvnc-1.0.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | neatvnc 1.0.4-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/neatvnc-1.0.4-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | neatvnc 1.0.4-r0 | ✅ PASS | 2026-12-02 | [log](../../tests/logs/8.0.6/x86_64/neatvnc-1.0.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | neatvnc 1.0.4-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/neatvnc-1.0.4-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.0.4**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add neatvnc=<version>`), sources in `ported/neatvnc/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates neatvnc`; port one with `scripts/port-update neatvnc`.

<details><summary>recipe.sh</summary>

```bash
# neatvnc: a VNC (RFB) server library: Tight, ZRLE, Raw and JPEG-based
# encodings done in a thread pool, damage tracking, TLS (VeNCrypt) and RSA-AES
# authentication, WebSocket transport. wayvnc is built on it.
VERSION=1.0.4; GIT=https://github.com/any1/neatvnc.git; REF=v1.0.4
DEPS="aml pixman zlib libjpeg-turbo gnutls nettle gmp libdrm-headers"
BUILDSYS=meson
# - jpeg, tls, nettle: on (Tight JPEG, VeNCrypt, RSA-AES and Apple DH);
# - gbm and h264 off: both need GPU buffers (GBM, a hardware or FFmpeg VAAPI
#   encoder); the frame buffers here are CPU memory;
# - drm_include_path: only drm_fourcc.h is needed (pixel format codes), taken
#   from libdrm-headers instead of asking pkg-config for a libdrm library.
MESON_ARGS_EXTRA=( -Djpeg=enabled -Dtls=enabled -Dnettle=enabled
                   -Dgbm=disabled -Dh264=disabled
                   "-Ddrm_include_path=$STAGE$PREFIX/include/libdrm-uapi"
                   -Dtests=false -Dexamples=false -Dbenchmarks=false )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
