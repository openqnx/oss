# gcr4 4.4.1

> GNOME library for certificates and key stores, API 4 (gcr-4, gck-2) for GTK 4

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://gitlab.gnome.org/GNOME/gcr.git (tag `4.4.1`) |
| Build system | Meson |
| QNX patches | 0 |
| Build dependencies | [`glib`](../glib/) [`libgcrypt`](../libgcrypt/) [`p11-kit`](../p11-kit/) [`gtk4`](../gtk4/) |
| Run-time dependencies | [`gettext`](../gettext/) [`glib`](../glib/) [`gtk4`](../gtk4/) [`libgcrypt`](../libgcrypt/) [`p11-kit`](../p11-kit/) [`pango`](../pango/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gcr4`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gcr4` (programs, shared libraries, run-time data) and `gcr4-dev` (headers, pkg-config/CMake files, static libraries; needs `gcr4`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gcr4`](https://openqnx.github.io/oss/package/x86_64/gcr4.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gcr4.html)) · [`gcr4-dev`](https://openqnx.github.io/oss/package/x86_64/gcr4-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gcr4-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gcr4` (dependencies come along); one version: `apk add gcr4=<version>` | `apk del gcr4` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gcr4` (dependencies first) | `oss-get remove gcr4` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gcr4-dev` the same way, by its own name (`apk add gcr4-dev`, `oss-get install gcr4-dev`, by hand with its own file and list `gcr4-dev.list`); remove it before `gcr4`, which it needs.

```sh
# on the QNX target, as root
apk add gcr4 gcr4-dev
apk add qnx-test-gcr4 && /usr/local/bin/qnx-port-tests/test_gcr4    # its on-target test, from tests-8.0.6-<arch>-g
apk del gcr4 gcr4-dev qnx-test-gcr4
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gcr4.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gcr4.list
rm var/lib/manual/gcr4.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gcr4` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (56 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild glib libgcrypt p11-kit gtk4
```

<details><summary>Full build chain (56)</summary>

[`brotli`](../brotli/) [`bzip2`](../bzip2/) [`cairo`](../cairo/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdbm`](../gdbm/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`glib`](../glib/) [`graphene`](../graphene/) [`graphite2`](../graphite2/) [`gtk4`](../gtk4/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`libepoxy`](../libepoxy/) [`libffi`](../libffi/) [`libgcrypt`](../libgcrypt/) [`libgpg-error`](../libgpg-error/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libtasn1`](../libtasn1/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libwebp`](../libwebp/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxft`](../libxft/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrender`](../libxrender/) [`lzo`](../lzo/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`p11-kit`](../p11-kit/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 4.4.1 --recurse-submodules --shallow-submodules \
    https://gitlab.gnome.org/GNOME/gcr.git src/gcr4
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/gcr4 src/gcr4 \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dgtk_doc=false \
      -Dintrospection=false \
      -Dvapi=false \
      -Dgtk4=true \
      -Dssh_agent=false \
      -Dsystemd=disabled \
      -Dcrypto=libgcrypt \
      -Dgpg_path=$PREFIX/bin/gpg
ninja -C build/$QNX_ARCH/gcr4
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/gcr4 install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gcr4: GNOME's certificate and key-store library, API 4 (gcr-4 + gck-2) -- what GTK 4 applications use (gcr 4 dropped the GTK 3 widgets of gcr 3). Installs next to the gcr component (gcr 3.41: gcr-base-3/gcr-ui-3/gck-1): every file has a different name -- libgcr-4.so.4 and libgck-2.so.2, include/gcr-4 and include/gck-2, gcr-4.pc/gck-2.pc, the gcr-4 message catalogue, gcr-viewer-gtk4 and libexec/gcr4-ssh-askpass -- and gcr 4 installs no GSettings schema, icons or D-Bus services.
- gtk4=true builds gcr-viewer-gtk4, the certificate viewer (the library itself does not link GTK). Introspection, Vala bindings and the API documentation are off, as in the gcr recipe. The SSH agent (gcr-ssh-agent) is off as in gcr 3: it is a systemd socket-activated user service with no place on QNX. The crypto backend is libgcrypt (the default, as in gcr 3). gpg_path names where the gnupg component installs gpg on the target: without it meson looks for gpg on the build machine and bakes that path in (it is only run for OpenPGP key listing, so gnupg is not a DEPS).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gcr4`.

### 5. What it installs

136 files under `/usr/local`: 6 shared-library entries, 1 programs, 34 headers.

```
/usr/local/lib/libgck-2.so
/usr/local/lib/libgck-2.so.2
/usr/local/lib/libgck-2.so.2.4.1
/usr/local/lib/libgcr-4.so
/usr/local/lib/libgcr-4.so.4
/usr/local/lib/libgcr-4.so.4.4.1
/usr/local/bin/gcr-viewer-gtk4
```

The complete list is `stage/<arch>/.manifest/gcr4` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gcr4
ls dists/8.0/*/ | grep '^gcr4-'
```

This writes `gcr4-<ver>-r0.tar.gz` (run time) and `gcr4-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gcr4
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gcr4-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gcr4-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gcr4`](../../tests/src/) links gcr4 the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gcr4`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gcr4
/usr/local/bin/qnx-port-tests/test_gcr4
```

```
== gcr4 ==
  ok   ...
PASS gcr4
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gcr4` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gcr4`](../../tests/src/) -- a program linked against gcr4 the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - gcr_parser_new
   - gcr_parser_parse_data on a PEM certificate + key bundle
   - two objects parsed: a Certificate and a Private Key
   - certificate label is its subject CN
   - an OpenSSH public key parses as one object
   - OpenSSH key labelled with its comment
   - a PEM block that is not a certificate is an error
   - PEM body decodes to the 891-byte DER certificate
   - gcr_simple_certificate_new
   - subject CN
   - issuer CN (self-signed)
   - subject O, OU and C
   - subject DN = issuer DN
   - certificate is its own issuer
   - X.509 version 3
   - serial number 1234ABCD
   - RSA key size 2048
   - SHA-1 fingerprint matches openssl
   - SHA-256 fingerprint matches openssl
   - issued 2026-10-31 10:44:36 UTC
   - expires 2046-10-26 10:44:36 UTC
   - basic constraints: a CA, no path length
   - three extensions (SKI, AKI, basic constraints)
   - basicConstraints extension (2.5.29.19): critical, CA
   - subjectKeyIdentifier (2.5.29.14): the 20 bytes openssl shows
   - ... and 7 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gcr4 4.4.1-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/gcr4-4.4.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gcr4 4.4.1-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/gcr4-4.4.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gcr4 4.4.1-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/gcr4-4.4.1-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gcr4 4.4.1-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/gcr4-4.4.1-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gcr4 4.4.1-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/gcr4-4.4.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gcr4 4.4.1-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/gcr4-4.4.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gcr4 4.4.1-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/gcr4-4.4.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gcr4 4.4.1-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/gcr4-4.4.1-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.4.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gcr4=<version>`), sources in `ported/gcr4/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gcr4`; port one with `scripts/port-update gcr4`.

<details><summary>recipe.sh</summary>

```bash
# gcr4: GNOME's certificate and key-store library, API 4 (gcr-4 + gck-2) --
# what GTK 4 applications use (gcr 4 dropped the GTK 3 widgets of gcr 3).
# Installs next to the gcr component (gcr 3.41: gcr-base-3/gcr-ui-3/gck-1):
# every file has a different name -- libgcr-4.so.4 and libgck-2.so.2,
# include/gcr-4 and include/gck-2, gcr-4.pc/gck-2.pc, the gcr-4 message
# catalogue, gcr-viewer-gtk4 and libexec/gcr4-ssh-askpass -- and gcr 4
# installs no GSettings schema, icons or D-Bus services.
VERSION=4.4.1; GIT=https://gitlab.gnome.org/GNOME/gcr.git; REF=4.4.1
DEPS="glib libgcrypt p11-kit gtk4"
BUILDSYS=meson
# gtk4=true builds gcr-viewer-gtk4, the certificate viewer (the library
# itself does not link GTK). Introspection, Vala bindings and the API
# documentation are off, as in the gcr recipe. The SSH agent
# (gcr-ssh-agent) is off as in gcr 3: it is a systemd socket-activated user
# service with no place on QNX. The crypto backend is libgcrypt (the default,
# as in gcr 3). gpg_path names where the gnupg component installs gpg on the
# target: without it meson looks for gpg on the build machine and bakes that
# path in (it is only run for OpenPGP key listing, so gnupg is not a DEPS).
MESON_ARGS_EXTRA=( -Dgtk_doc=false -Dintrospection=false -Dvapi=false
                   -Dgtk4=true -Dssh_agent=false -Dsystemd=disabled
                   -Dcrypto=libgcrypt -Dgpg_path=$PREFIX/bin/gpg )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
