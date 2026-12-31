# aria2 1.37.0

> Download utility for HTTP, FTP, SFTP, BitTorrent and Metalink

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/aria2/aria2/releases/download/release-1.37.0/aria2-1.37.0.tar.xz |
| SHA-256 | `60a420ad7085eb616cb6e2bdf0a7206d68ff3d37fb5a956dc44242eb2f79b66b` |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | [`gnutls`](../gnutls/) [`nettle`](../nettle/) [`gmp`](../gmp/) [`c-ares`](../c-ares/) [`libssh2`](../libssh2/) [`libxml2`](../libxml2/) [`sqlite`](../sqlite/) [`zlib`](../zlib/) |
| Run-time dependencies | [`c-ares`](../c-ares/) [`gmp`](../gmp/) [`gnutls`](../gnutls/) [`libssh2`](../libssh2/) [`libxml2`](../libxml2/) [`nettle`](../nettle/) [`sqlite`](../sqlite/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_aria2`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `aria2` (programs, shared libraries, run-time data) and `aria2-dev` (headers, pkg-config/CMake files, static libraries; needs `aria2`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`aria2`](https://openqnx.github.io/oss/package/x86_64/aria2.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/aria2.html)) · [`aria2-dev`](https://openqnx.github.io/oss/package/x86_64/aria2-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/aria2-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add aria2` (dependencies come along); one version: `apk add aria2=<version>` | `apk del aria2` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install aria2` (dependencies first) | `oss-get remove aria2` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`aria2-dev` the same way, by its own name (`apk add aria2-dev`, `oss-get install aria2-dev`, by hand with its own file and list `aria2-dev.list`); remove it before `aria2`, which it needs.

```sh
# on the QNX target, as root
apk add aria2 aria2-dev
apk add qnx-test-aria2 && /usr/local/bin/qnx-port-tests/test_aria2    # its on-target test, from tests-8.0.6-<arch>
apk del aria2 aria2-dev qnx-test-aria2
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/aria2.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/aria2.list
rm var/lib/manual/aria2.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild aria2` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (24 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild gnutls nettle gmp c-ares libssh2 libxml2 sqlite zlib
```

<details><summary>Full build chain (24)</summary>

[`brotli`](../brotli/) [`bzip2`](../bzip2/) [`c-ares`](../c-ares/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`gmp`](../gmp/) [`gnutls`](../gnutls/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libidn2`](../libidn2/) [`libssh2`](../libssh2/) [`libtasn1`](../libtasn1/) [`libunistring`](../libunistring/) [`libxml2`](../libxml2/) [`ncurses`](../ncurses/) [`nettle`](../nettle/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://github.com/aria2/aria2/releases/download/release-1.37.0/aria2-1.37.0.tar.xz
mkdir -p dist src/aria2
curl -fL -o dist/$(basename $URL) $URL
echo "60a420ad7085eb616cb6e2bdf0a7206d68ff3d37fb5a956dc44242eb2f79b66b  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/aria2 --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/aria2 < ports/aria2/patches/0001-nettle-4.patch
```

**[`0001-nettle-4.patch`](patches/0001-nettle-4.patch)** — Build with Nettle 4.

> Its digest functions no longer take the length: they always write the whole
> digest, which is the length aria2 asked for.

Touches: `src/LibnettleMessageDigestImpl.cc` · Upstream status: suitable for upstream

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/aria2 && cd build/$QNX_ARCH/aria2
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/aria2/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --disable-nls \
    --without-openssl \
    --with-gnutls \
    --with-libnettle \
    --with-libgmp \
    --without-libgcrypt \
    --without-libexpat \
    --with-libxml2 \
    --with-libssh2 \
    --with-libcares \
    --with-sqlite3 \
    --with-libz \
    --disable-epoll \
    --with-ca-bundle="$PREFIX/ssl/cert.pem" \
    --with-bashcompletiondir="$PREFIX/share/bash-completion/completions"
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- aria2: a download program for HTTP(S), FTP, SFTP, BitTorrent and Metalink that fetches one file from several places at once; it can run as a daemon controlled over JSON-RPC (off unless asked for).
- GnuTLS, not OpenSSL: aria2's licence allows linking with OpenSSL only under OpenSSL's licence of before version 3. epoll is an emulation on QNX without edge triggering; aria2 has poll() too.
- -pipe: the compiler driver qcc hands it on to the compiler, which refuses it.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH aria2`.

### 5. What it installs

12 files under `/usr/local`, 1 programs.

```
/usr/local/bin/aria2c
```

The complete list is `stage/<arch>/.manifest/aria2` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa aria2
ls dists/8.0/*/ | grep '^aria2-'
```

This writes `aria2-<ver>-r0.tar.gz` (run time) and `aria2-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add aria2
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/aria2-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/aria2-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_aria2`](../../tests/src/) links aria2 the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-aria2`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-aria2
/usr/local/bin/qnx-port-tests/test_aria2
```

```
== aria2 ==
  ok   ...
PASS aria2
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_aria2` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_aria2`](../../tests/src/) -- a program linked against aria2 the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version
   - feature …
   - --help
   - download in pieces, checksum right
   - more than one piece was asked for
   - a wrong checksum is an error
   - Metalink
   - torrent: the info hash
   - JSON-RPC answers …

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | aria2 1.37.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/aria2-1.37.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | aria2 1.37.0-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/aria2-1.37.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | aria2 1.37.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/aria2-1.37.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | aria2 1.37.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/aria2-1.37.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.37.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add aria2=<version>`), sources in `ported/aria2/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates aria2`; port one with `scripts/port-update aria2`.

<details><summary>recipe.sh</summary>

```bash
# aria2: a download program for HTTP(S), FTP, SFTP, BitTorrent and Metalink
# that fetches one file from several places at once; it can run as a daemon
# controlled over JSON-RPC (off unless asked for).
VERSION=1.37.0
TARBALL=https://github.com/aria2/aria2/releases/download/release-1.37.0/aria2-1.37.0.tar.xz
SHA256=60a420ad7085eb616cb6e2bdf0a7206d68ff3d37fb5a956dc44242eb2f79b66b
DEPS="gnutls nettle gmp c-ares libssh2 libxml2 sqlite zlib"
RUNTIME_DEPS="ca-certificates"
BUILDSYS=autotools
# GnuTLS, not OpenSSL: aria2's licence allows linking with OpenSSL only under
# OpenSSL's licence of before version 3.
# epoll is an emulation on QNX without edge triggering; aria2 has poll() too.
CONF_ARGS_EXTRA=( --disable-nls --without-openssl --with-gnutls --with-libnettle --with-libgmp --without-libgcrypt
                  --without-libexpat --with-libxml2 --with-libssh2 --with-libcares --with-sqlite3 --with-libz
                  --disable-epoll --with-ca-bundle="$PREFIX/ssl/cert.pem"
                  --with-bashcompletiondir="$PREFIX/share/bash-completion/completions" )
# -pipe: the compiler driver qcc hands it on to the compiler, which refuses it.
do_patch() { sed -i 's/\(EXTRAC[X]*FLAGS\) -pipe"/\1"/' "$SRCROOT/configure"; ! grep -q -e '-pipe"' "$SRCROOT/configure"; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
