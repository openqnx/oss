# wget 1.25.0

> GNU Wget, non-interactive HTTP, HTTPS and FTP downloader

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://ftp.gnu.org/gnu/wget/wget-1.25.0.tar.gz |
| SHA-256 | `766e48423e79359ea31e41db9e5c289675947a7fcf2efdcedb726ac9d0da3784` |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | [`gnutls`](../gnutls/) [`libidn2`](../libidn2/) [`zlib`](../zlib/) [`pcre2`](../pcre2/) [`libpsl`](../libpsl/) |
| Run-time dependencies | [`gnutls`](../gnutls/) [`libiconv`](../libiconv/) [`libpsl`](../libpsl/) [`libunistring`](../libunistring/) [`nettle`](../nettle/) [`pcre2`](../pcre2/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_cli_tools`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `wget` (programs, shared libraries, run-time data) and `wget-dev` (headers, pkg-config/CMake files, static libraries; needs `wget`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`wget`](https://openqnx.github.io/oss/package/x86_64/wget.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/wget.html)) · [`wget-dev`](https://openqnx.github.io/oss/package/x86_64/wget-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/wget-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add wget` (dependencies come along); one version: `apk add wget=<version>` | `apk del wget` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install wget` (dependencies first) | `oss-get remove wget` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`wget-dev` the same way, by its own name (`apk add wget-dev`, `oss-get install wget-dev`, by hand with its own file and list `wget-dev.list`); remove it before `wget`, which it needs.

```sh
# on the QNX target, as root
apk add wget wget-dev
apk add qnx-test-cli-tools && /usr/local/bin/qnx-port-tests/test_cli_tools    # its on-target test, from tests-8.0.6-<arch>
apk del wget wget-dev qnx-test-cli-tools
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/wget.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/wget.list
rm var/lib/manual/wget.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild wget` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (15 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild gnutls libidn2 zlib pcre2 libpsl
```

<details><summary>Full build chain (15)</summary>

[`brotli`](../brotli/) [`bzip2`](../bzip2/) [`gettext`](../gettext/) [`gmp`](../gmp/) [`gnutls`](../gnutls/) [`libiconv`](../libiconv/) [`libidn2`](../libidn2/) [`libpsl`](../libpsl/) [`libtasn1`](../libtasn1/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`nettle`](../nettle/) [`pcre2`](../pcre2/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://ftp.gnu.org/gnu/wget/wget-1.25.0.tar.gz
mkdir -p dist src/wget
curl -fL -o dist/$(basename $URL) $URL
echo "766e48423e79359ea31e41db9e5c289675947a7fcf2efdcedb726ac9d0da3784  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/wget --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/wget < ports/wget/patches/0001-nettle-4-md4-digest.patch
```

**[`0001-nettle-4-md4-digest.patch`](patches/0001-nettle-4-md4-digest.patch)** — http-ntlm: build against Nettle 4 (digest functions take no length).

> wget links Nettle directly for NTLM authentication (MD4 and DES in
> src/http-ntlm.c) when it is built with GnuTLS.  Nettle 4.0 removed the
> length argument of all *_digest functions -- they always write the whole
> digest -- so nettle_md4_digest(&MD4, MD4_DIGEST_SIZE, ntbuffer) no longer
> compiles ("too many arguments to function").  Call it with two arguments
> when <nettle/version.h> says Nettle 4 or newer; the three-argument call is
> kept for older versions.  The digest written is the same 16 bytes.

Touches: `src/http-ntlm.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/wget && cd build/$QNX_ARCH/wget
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/wget/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --with-ssl=gnutls \
    --disable-nls \
    --without-libuuid \
    --disable-iri \
    --without-metalink
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- wget: non-interactive HTTP/HTTPS/FTP downloader (TLS through GnuTLS, IDN, recursive mirroring).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH wget`.

### 5. What it installs

4 files under `/usr/local`, 1 programs.

```
/usr/local/bin/wget
```

The complete list is `stage/<arch>/.manifest/wget` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa wget
ls dists/8.0/*/ | grep '^wget-'
```

This writes `wget-<ver>-r0.tar.gz` (run time) and `wget-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add wget
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/wget-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/wget-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_cli_tools`](../../tests/src/) links wget the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-cli-tools`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-cli-tools
/usr/local/bin/qnx-port-tests/test_cli_tools
```

```
== wget ==
  ok   ...
PASS wget
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_cli_tools` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_cli_tools`](../../tests/src/) -- a program linked against wget the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - ed: substitute and append
   - patch: hunk applied
   - patch -R: reversed
   - lzip: compressed (… -> … bytes, LZIP magic)
   - lzip -t: integrity
   - lzip -d: identical
   - wget: … (… bytes, gzip)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | ed 1.22.5-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/ed-1.22.5-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | lzip 1.26-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/lzip-1.26-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | patch 2.8-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/patch-2.8-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | wget 1.25.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/wget-1.25.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ed 1.22.5-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/ed-1.22.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | patch 2.8-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/patch-2.8-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/wget-1.25.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ed 1.22.6-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/ed-1.22.6-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lzip 1.26-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/lzip-1.26-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | patch 2.8.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/patch-2.8.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r1 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/wget-1.25.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | patch 2.8.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/patch-2.8.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r2 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/wget-1.25.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r3 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/wget-1.25.0-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ed 1.22.6-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/ed-1.22.6-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lzip 1.26-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/lzip-1.26-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | patch 2.8.1-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/patch-2.8.1-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r4 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/wget-1.25.0-r4.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r5 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/wget-1.25.0-r5.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ed 1.22.6-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/ed-1.22.6-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lzip 1.26-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/lzip-1.26-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | patch 2.8.1-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/patch-2.8.1-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r6 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/wget-1.25.0-r6.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | ed 1.22.5-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/ed-1.22.5-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | lzip 1.26-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/lzip-1.26-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | patch 2.8-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/patch-2.8-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | wget 1.25.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/wget-1.25.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ed 1.22.5-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/ed-1.22.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | patch 2.8-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/patch-2.8-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/wget-1.25.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ed 1.22.6-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/ed-1.22.6-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lzip 1.26-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/lzip-1.26-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | patch 2.8.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/patch-2.8.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r1 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/wget-1.25.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | patch 2.8.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/patch-2.8.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r2 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/wget-1.25.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r3 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/wget-1.25.0-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ed 1.22.6-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/ed-1.22.6-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lzip 1.26-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/lzip-1.26-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | patch 2.8.1-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/patch-2.8.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r4 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/wget-1.25.0-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r5 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/wget-1.25.0-r5.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ed 1.22.6-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/ed-1.22.6-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wget 1.25.0-r6 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/wget-1.25.0-r6.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lzip 1.26-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/lzip-1.26-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | patch 2.8.1-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/patch-2.8.1-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.25.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add wget=<version>`), sources in `ported/wget/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates wget`; port one with `scripts/port-update wget`.

<details><summary>recipe.sh</summary>

```bash
# wget: non-interactive HTTP/HTTPS/FTP downloader (TLS through GnuTLS, IDN, recursive mirroring).
VERSION=1.25.0
TARBALL=https://ftp.gnu.org/gnu/wget/wget-1.25.0.tar.gz
SHA256=766e48423e79359ea31e41db9e5c289675947a7fcf2efdcedb726ac9d0da3784
DEPS="gnutls libidn2 zlib pcre2 libpsl"
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --with-ssl=gnutls --disable-nls --without-libuuid --disable-iri --without-metalink )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
