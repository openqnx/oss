# sane-airscan 0.99.38

> SANE driver for eSCL (AirScan) and WSD network scanners

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/alexpevzner/sane-airscan.git (tag `0.99.38`) |
| Build system | Meson |
| QNX patches | 5 |
| Build dependencies | [`sane-backends`](../sane-backends/) [`avahi`](../avahi/) [`gnutls`](../gnutls/) [`libxml2`](../libxml2/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libtiff`](../libtiff/) |
| Run-time dependencies | [`avahi`](../avahi/) [`gnutls`](../gnutls/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libtiff`](../libtiff/) [`libxml2`](../libxml2/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_sane_airscan`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `sane-airscan` (programs, shared libraries, run-time data) and `sane-airscan-dev` (headers, pkg-config/CMake files, static libraries; needs `sane-airscan`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`sane-airscan`](https://openqnx.github.io/oss/package/x86_64/sane-airscan.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sane-airscan.html)) · [`sane-airscan-dev`](https://openqnx.github.io/oss/package/x86_64/sane-airscan-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sane-airscan-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add sane-airscan` (dependencies come along); one version: `apk add sane-airscan=<version>` | `apk del sane-airscan` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install sane-airscan` (dependencies first) | `oss-get remove sane-airscan` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`sane-airscan-dev` the same way, by its own name (`apk add sane-airscan-dev`, `oss-get install sane-airscan-dev`, by hand with its own file and list `sane-airscan-dev.list`); remove it before `sane-airscan`, which it needs.

```sh
# on the QNX target, as root
apk add sane-airscan sane-airscan-dev
apk add qnx-test-sane-airscan && /usr/local/bin/qnx-port-tests/test_sane_airscan    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del sane-airscan sane-airscan-dev qnx-test-sane-airscan
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/sane-airscan.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/sane-airscan.list
rm var/lib/manual/sane-airscan.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild sane-airscan` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (40 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild sane-backends avahi gnutls libxml2 libjpeg-turbo libpng libtiff
```

<details><summary>Full build chain (40)</summary>

[`avahi`](../avahi/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`c-ares`](../c-ares/) [`curl`](../curl/) [`dbus`](../dbus/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`glib`](../glib/) [`gmp`](../gmp/) [`gnutls`](../gnutls/) [`gobject-introspection`](../gobject-introspection/) [`libdaemon`](../libdaemon/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libidn2`](../libidn2/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libtasn1`](../libtasn1/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libusb`](../libusb/) [`libwebp`](../libwebp/) [`libxml2`](../libxml2/) [`ncurses`](../ncurses/) [`nettle`](../nettle/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`python3`](../python3/) [`readline`](../readline/) [`sane-backends`](../sane-backends/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 0.99.38 --recurse-submodules --shallow-submodules \
    https://github.com/alexpevzner/sane-airscan.git src/sane-airscan
```

### 3. Apply the QNX patches

5 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/sane-airscan < ports/sane-airscan/patches/0001-qnx-platform-features.patch
patch -p1 -d src/sane-airscan < ports/sane-airscan/patches/0002-qnx-program-name.patch
patch -p1 -d src/sane-airscan < ports/sane-airscan/patches/0003-config-dir-follows-sysconfdir.patch
patch -p1 -d src/sane-airscan < ports/sane-airscan/patches/0004-qnx-sockaddr-dl-header.patch
patch -p1 -d src/sane-airscan < ports/sane-airscan/patches/0005-qnx-memrchr.patch
```

**[`0001-qnx-platform-features.patch`](patches/0001-qnx-platform-features.patch)** — Describe QNX's platform features.

> airscan.h selects, per operating system, how the backend wakes its event
> loop, watches for network address changes, joins multicast groups and
> converts byte order; it knows Linux and the BSDs, and on anything else
> there is no <endian.h> choice at all (le16toh() undeclared in the BMP
> decoder and in the IP address code) and no address-change notification.
> QNX 8 has eventfd() (libeventfd), a BSD-derived network stack with the
> AF_ROUTE routing socket (RTM_NEWADDR/RTM_DELADDR) and struct ip_mreqn,
> and the le/be conversion functions in <net/netbyte.h>.

Touches: `airscan.h`, `airscan-bmp.c`, `airscan-ip.c` · Upstream status: Pending

**[`0002-qnx-program-name.patch`](patches/0002-qnx-program-name.patch)** — Get the program name on QNX.

> os_progname_init() reads /proc/self/exe on Linux and uses sysctl() on the
> BSDs; every other system stops the build with "#error FIX ME". QNX has
> neither (its /proc has no "exe" link), but its C library keeps the
> program's name in __progname. The name only selects per-program settings
> in the configuration file and names the trace files.

Touches: `airscan-os.c` · Upstream status: Pending

**[`0003-config-dir-follows-sysconfdir.patch`](patches/0003-config-dir-follows-sysconfdir.patch)** — Read the configuration from the directory it is installed to.

> meson installs airscan.conf and the dll.d entry under <sysconfdir>/sane.d,
> but the backend looks for airscan.conf in "/etc/sane.d/" whatever the
> prefix is (CONFIG_SANE_CONFIG_DIR, which airscan.h only sets when the
> build has not). With a prefix of /usr/local the installed airscan.conf was
> never read. Pass the installation directory to the compiler.

Touches: `meson.build` · Upstream status: Pending

**[`0004-qnx-sockaddr-dl-header.patch`](patches/0004-qnx-sockaddr-dl-header.patch)** — Include <net/if_dl.h> on QNX for struct sockaddr_dl.

> QNX has no IP_PKTINFO; like OpenBSD it reports the receiving interface of
> a datagram with IP_RECVIF, as a struct sockaddr_dl. The header that
> declares the structure is included only when BSD is defined, which QNX
> does not define, and airscan-wsdd.c stops with "invalid use of undefined
> type 'struct sockaddr_dl'".

Touches: `airscan-wsdd.c` · Upstream status: QNX-specific

**[`0005-qnx-memrchr.patch`](patches/0005-qnx-memrchr.patch)** — Provide memrchr() on QNX.

> airscan-http.c calls memrchr(), a GNU extension that QNX's C library does
> not have: the call is compiled as an implicitly declared function that
> returns int and the library does not link. Add a small local version.

Touches: `airscan-http.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/sane-airscan src/sane-airscan \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      --sysconfdir="$PREFIX/etc"
ninja -C build/$QNX_ARCH/sane-airscan
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/sane-airscan install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- sane-airscan: the SANE driver for network scanners and multifunction printers that speak eSCL (Apple AirScan/AirPrint scanning) or WSD (WS-Scan) -- most network scanners made since about 2015 work with it without a vendor driver. Installed as lib/sane/libsane-airscan.so.1 with an entry in etc/sane.d/dll.d, so every SANE program (scanimage, saned) finds it; airscan-discover lists the scanners it sees on the network.
- sane-backends: <sane/sane.h>, and libsane's loader at run time. avahi: finds scanners with mDNS/DNS-SD. gnutls: random UUIDs and digests. libxml2: scanner capabilities and SOAP. libjpeg-turbo, libpng, libtiff: decoding what the scanner sends.
- The configuration goes next to sane-backends' (etc/sane.d under the prefix).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH sane-airscan`.

### 5. What it installs

7 files under `/usr/local`, 1 programs.

```
/usr/local/bin/airscan-discover
```

The complete list is `stage/<arch>/.manifest/sane-airscan` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa sane-airscan
ls dists/8.0/*/ | grep '^sane-airscan-'
```

This writes `sane-airscan-<ver>-r0.tar.gz` (run time) and `sane-airscan-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add sane-airscan
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/sane-airscan-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/sane-airscan-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_sane_airscan`](../../tests/src/) links sane-airscan the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-sane-airscan`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-sane-airscan
/usr/local/bin/qnx-port-tests/test_sane_airscan
```

```
== sane-airscan ==
  ok   ...
PASS sane-airscan
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_sane_airscan` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_sane_airscan`](../../tests/src/) -- a program linked against sane-airscan the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - lib/sane/libsane-airscan.so.1 installed
   - etc/sane.d/dll.d/airscan names the driver
   - etc/sane.d/airscan.conf installed
   - airscan-discover -h prints its usage
   - page for the simulated scanner made with the test driver
   - simulated eSCL scanner listening on 127.0.0.1:…
   - scanimage -L lists the configured device: …
   - the list names the device
   - the driver fetched ScannerCapabilities
   - resolutions offered: 75|150dpi
   - modes offered: Color and Gray
   - scan delivered a PPM (…)
   - 50 x 40 mm at 75 dpi -> … pixels
   - the page's contents arrived (white: … of … samples below 248)
   - the job asked for 75 dpi
   - the job's region is 50 mm wide in 1/300 inch (590)
   - the page was fetched (NextDocument)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sane-airscan 0.99.38-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/sane-airscan-0.99.38-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sane-airscan 0.99.38-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/sane-airscan-0.99.38-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sane-airscan 0.99.38-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/sane-airscan-0.99.38-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sane-airscan 0.99.38-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/sane-airscan-0.99.38-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.99.38**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add sane-airscan=<version>`), sources in `ported/sane-airscan/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates sane-airscan`; port one with `scripts/port-update sane-airscan`.

<details><summary>recipe.sh</summary>

```bash
# sane-airscan: the SANE driver for network scanners and multifunction
# printers that speak eSCL (Apple AirScan/AirPrint scanning) or WSD (WS-Scan)
# -- most network scanners made since about 2015 work with it without a
# vendor driver. Installed as lib/sane/libsane-airscan.so.1 with an entry in
# etc/sane.d/dll.d, so every SANE program (scanimage, saned) finds it;
# airscan-discover lists the scanners it sees on the network.
VERSION=0.99.38; GIT=https://github.com/alexpevzner/sane-airscan.git; REF=0.99.38
BUILDSYS=meson
# sane-backends: <sane/sane.h>, and libsane's loader at run time. avahi:
# finds scanners with mDNS/DNS-SD. gnutls: random UUIDs and digests.
# libxml2: scanner capabilities and SOAP. libjpeg-turbo, libpng, libtiff:
# decoding what the scanner sends.
DEPS="sane-backends avahi gnutls libxml2 libjpeg-turbo libpng libtiff"
RUNTIME_DEPS="sane-backends"
# The configuration goes next to sane-backends' (etc/sane.d under the prefix).
MESON_ARGS_EXTRA=( --sysconfdir="$PREFIX/etc" )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
