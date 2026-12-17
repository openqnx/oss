# curl 8.24.0

> Command line tool and library for transferring data with URLs

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/curl/curl.git (tag `curl-8_24_0`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`openssl`](../openssl/) [`zlib`](../zlib/) [`nghttp2`](../nghttp2/) [`c-ares`](../c-ares/) [`brotli`](../brotli/) [`zstd`](../zstd/) |
| Run-time dependencies | [`brotli`](../brotli/) [`c-ares`](../c-ares/) [`libidn2`](../libidn2/) [`nghttp2`](../nghttp2/) [`openssl`](../openssl/) [`zlib`](../zlib/) [`zstd`](../zstd/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_curl`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `curl` (programs, shared libraries, run-time data) and `curl-dev` (headers, pkg-config/CMake files, static libraries; needs `curl`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`curl`](https://openqnx.github.io/oss/package/x86_64/curl.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/curl.html)) · [`curl-dev`](https://openqnx.github.io/oss/package/x86_64/curl-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/curl-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add curl` (dependencies come along); one version: `apk add curl=<version>` | `apk del curl` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install curl` (dependencies first) | `oss-get remove curl` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`curl-dev` the same way, by its own name (`apk add curl-dev`, `oss-get install curl-dev`, by hand with its own file and list `curl-dev.list`); remove it before `curl`, which it needs.

```sh
# on the QNX target, as root
apk add curl curl-dev
apk add qnx-test-curl && /usr/local/bin/qnx-port-tests/test_curl    # its on-target test, from tests-8.0.6-<arch>
apk del curl curl-dev qnx-test-curl
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/curl.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/curl.list
rm var/lib/manual/curl.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild curl` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (6 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild openssl zlib nghttp2 c-ares brotli zstd
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b curl-8_24_0 --recurse-submodules --shallow-submodules \
    https://github.com/curl/curl.git src/curl
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/curl -B build/$QNX_ARCH/curl -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DBUILD_CURL_EXE=ON \
      -DBUILD_TESTING=OFF \
      -DCURL_USE_OPENSSL=ON \
      -DOPENSSL_ROOT_DIR="$STAGE$PREFIX" \
      -DUSE_NGHTTP2=ON \
      -DENABLE_ARES=ON \
      -DCURL_BROTLI=ON \
      -DCURL_ZSTD=ON \
      -DCURL_USE_LIBPSL=OFF \
      -DCURL_USE_LIBSSH2=OFF \
      -DCMAKE_POSITION_INDEPENDENT_CODE=ON
cmake --build build/$QNX_ARCH/curl -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/curl
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- wcurl (a shell script curl installs) calls tr and fold, which a QNX target does not have (user 2026-12-11: coreutils as a run-time dependency).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH curl`.

### 5. What it installs

571 files under `/usr/local`: 1 shared-library entries, 3 programs, 12 headers.

```
/usr/local/lib/libcurl.so
/usr/local/bin/curl
/usr/local/bin/curl-config
/usr/local/bin/wcurl
```

The complete list is `stage/<arch>/.manifest/curl` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa curl
ls dists/8.0/*/ | grep '^curl-'
```

This writes `curl-<ver>-r0.tar.gz` (run time) and `curl-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add curl
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/curl-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/curl-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_curl`](../../tests/src/) links curl the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-curl`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-curl
/usr/local/bin/qnx-port-tests/test_curl
```

```
== curl ==
  ok   ...
PASS curl
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_curl` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_curl`](../../tests/src/) -- a program linked against curl the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - curl_version_info
   - built with TLS support
   - TLS backend named
   - curl_url_set parses a URL
   - host extracted
   - curl_global_init
   - bind loopback
   - curl_easy_perform over loopback
   - HTTP 200 received
   - response body matches

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | curl 8.11.1-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/curl-8.11.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | curl 8.11.1-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/curl-8.11.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.11.1-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/curl-8.11.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.23.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/curl-8.23.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.23.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/curl-8.23.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.23.0-r2 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/curl-8.23.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.24.0-r0 | ✅ PASS | 2026-12-17 | [log](../../tests/logs/8.0.6/aarch64le/curl-8.24.0-r0.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | curl 8.11.1-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/curl-8.11.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | curl 8.11.1-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/curl-8.11.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.11.1-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/curl-8.11.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.23.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/curl-8.23.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.23.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/curl-8.23.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.23.0-r2 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/x86_64/curl-8.23.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | curl 8.24.0-r0 | ✅ PASS | 2026-12-17 | [log](../../tests/logs/8.0.6/x86_64/curl-8.24.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **8.24.0**. Kept from earlier: `8.11.1` ([recipe and patches](versions/8.11.1/)), `8.23.0` ([recipe and patches](versions/8.23.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add curl=<version>`), sources in `ported/curl/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates curl`; port one with `scripts/port-update curl`.

<details><summary>recipe.sh</summary>

```bash
VERSION=8.24.0; GIT=https://github.com/curl/curl.git; REF=curl-8_24_0
DEPS="openssl zlib nghttp2 c-ares brotli zstd"
# wcurl (a shell script curl installs) calls tr and fold, which a QNX target does not have
# (user 2026-12-11: coreutils as a run-time dependency).
RUNTIME_DEPS="coreutils"
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBUILD_CURL_EXE=ON -DBUILD_TESTING=OFF
                   -DCURL_USE_OPENSSL=ON -DOPENSSL_ROOT_DIR="$STAGE$PREFIX"
                   -DUSE_NGHTTP2=ON -DENABLE_ARES=ON
                   -DCURL_BROTLI=ON -DCURL_ZSTD=ON
                   -DCURL_USE_LIBPSL=OFF -DCURL_USE_LIBSSH2=OFF
                   -DCMAKE_POSITION_INDEPENDENT_CODE=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
