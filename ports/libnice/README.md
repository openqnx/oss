# libnice 0.1.24

> libnice: ICE (RFC 8445), STUN and TURN for NAT traversal, with the GStreamer nicesrc/nicesink elements

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://gitlab.freedesktop.org/libnice/libnice.git (tag `0.1.24`) |
| Build system | Meson |
| QNX patches | 0 |
| Build dependencies | [`glib`](../glib/) [`openssl`](../openssl/) [`gstreamer`](../gstreamer/) |
| Run-time dependencies | [`glib`](../glib/) [`gstreamer`](../gstreamer/) [`openssl`](../openssl/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libnice`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libnice` (programs, shared libraries, run-time data) and `libnice-dev` (headers, pkg-config/CMake files, static libraries; needs `libnice`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libnice`](https://openqnx.github.io/oss/package/x86_64/libnice.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libnice.html)) · [`libnice-dev`](https://openqnx.github.io/oss/package/x86_64/libnice-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libnice-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libnice` (dependencies come along); one version: `apk add libnice=<version>` | `apk del libnice` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libnice` (dependencies first) | `oss-get remove libnice` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libnice-dev` the same way, by its own name (`apk add libnice-dev`, `oss-get install libnice-dev`, by hand with its own file and list `libnice-dev.list`); remove it before `libnice`, which it needs.

```sh
# on the QNX target, as root
apk add libnice libnice-dev
apk add qnx-test-libnice && /usr/local/bin/qnx-port-tests/test_libnice    # its on-target test, from tests-8.0.6-<arch>-l
apk del libnice libnice-dev qnx-test-libnice
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libnice.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libnice.list
rm var/lib/manual/libnice.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libnice` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (19 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild glib openssl gstreamer
```

<details><summary>Full build chain (19)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`glib`](../glib/) [`gstreamer`](../gstreamer/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`libxml2`](../libxml2/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 0.1.24 --recurse-submodules --shallow-submodules \
    https://gitlab.freedesktop.org/libnice/libnice.git src/libnice
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/libnice src/libnice \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dcrypto-library=openssl \
      -Dgstreamer=enabled \
      -Dgupnp=disabled \
      -Dintrospection=disabled \
      -Dexamples=disabled \
      -Dtests=disabled \
      -Dgtk_doc=disabled
ninja -C build/$QNX_ARCH/libnice
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/libnice install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libnice: an implementation of ICE (Interactive Connectivity Establishment, RFC 8445/5245), STUN (RFC 5389) and TURN (RFC 5766) on GLib -- NAT traversal for peer-to-peer media: gathering host, server-reflexive and relayed candidates, connectivity checks, pseudo-TCP. With the GStreamer elements nicesrc and nicesink; GStreamer's webrtcbin needs it.
- glib: GObject/GIO; openssl: HMAC-SHA1/MD5 for STUN message integrity and the random numbers; gstreamer: the nicesrc/nicesink plugin (libgstnice.so).
- crypto-library=openssl: named, so that "auto" cannot take GnuTLS when it is staged. No UPnP port mapping (gupnp-igd is not ported), no introspection data (cross build), no examples, tests or API documentation. The interface list comes from getifaddrs(), which QNX has.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libnice`.

### 5. What it installs

27 files under `/usr/local`: 3 shared-library entries, 2 programs, 17 headers.

```
/usr/local/lib/libnice.so
/usr/local/lib/libnice.so.10
/usr/local/lib/libnice.so.10.16.0
/usr/local/bin/stunbdc
/usr/local/bin/stund
```

The complete list is `stage/<arch>/.manifest/libnice` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libnice
ls dists/8.0/*/ | grep '^libnice-'
```

This writes `libnice-<ver>-r0.tar.gz` (run time) and `libnice-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libnice
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libnice-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libnice-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libnice`](../../tests/src/) links libnice the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libnice`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libnice
/usr/local/bin/qnx-port-tests/test_libnice
```

```
== libnice ==
  ok   ...
PASS libnice
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libnice` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libnice`](../../tests/src/) -- a program linked against libnice the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - buffer length check: 10 bytes are incomplete, the whole message is 108 bytes
   - both agents finished gathering candidates
   - reliable mode: candidate gathering
   - gst-inspect-1.0 knows the nicesrc and nicesink elements

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libnice 0.1.24-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/libnice-0.1.24-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libnice 0.1.24-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libnice-0.1.24-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libnice 0.1.24-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/libnice-0.1.24-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libnice 0.1.24-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libnice-0.1.24-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.1.24**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libnice=<version>`), sources in `ported/libnice/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libnice`; port one with `scripts/port-update libnice`.

<details><summary>recipe.sh</summary>

```bash
# libnice: an implementation of ICE (Interactive Connectivity Establishment,
# RFC 8445/5245), STUN (RFC 5389) and TURN (RFC 5766) on GLib -- NAT
# traversal for peer-to-peer media: gathering host, server-reflexive and
# relayed candidates, connectivity checks, pseudo-TCP. With the GStreamer
# elements nicesrc and nicesink; GStreamer's webrtcbin needs it.
VERSION=0.1.24; GIT=https://gitlab.freedesktop.org/libnice/libnice.git; REF=0.1.24
# glib: GObject/GIO; openssl: HMAC-SHA1/MD5 for STUN message integrity and
# the random numbers; gstreamer: the nicesrc/nicesink plugin (libgstnice.so).
DEPS="glib openssl gstreamer"
BUILDSYS=meson
# crypto-library=openssl: named, so that "auto" cannot take GnuTLS when it
# is staged. No UPnP port mapping (gupnp-igd is not ported), no
# introspection data (cross build), no examples, tests or API documentation.
# The interface list comes from getifaddrs(), which QNX has.
MESON_ARGS_EXTRA=( -Dcrypto-library=openssl -Dgstreamer=enabled -Dgupnp=disabled
                   -Dintrospection=disabled -Dexamples=disabled -Dtests=disabled -Dgtk_doc=disabled )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
