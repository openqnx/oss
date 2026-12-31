# cpp-httplib 0.73.0

> C++ HTTP/HTTPS server and client library

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/yhirose/cpp-httplib.git (tag `v0.73.0`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`openssl`](../openssl/) [`zlib`](../zlib/) [`brotli`](../brotli/) [`zstd`](../zstd/) |
| Run-time dependencies | [`brotli`](../brotli/) [`openssl`](../openssl/) [`zlib`](../zlib/) [`zstd`](../zstd/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_cpp_httplib`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `cpp-httplib` (programs, shared libraries, run-time data) and `cpp-httplib-dev` (headers, pkg-config/CMake files, static libraries; needs `cpp-httplib`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`cpp-httplib`](https://openqnx.github.io/oss/package/x86_64/cpp-httplib.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/cpp-httplib.html)) · [`cpp-httplib-dev`](https://openqnx.github.io/oss/package/x86_64/cpp-httplib-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/cpp-httplib-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add cpp-httplib` (dependencies come along); one version: `apk add cpp-httplib=<version>` | `apk del cpp-httplib` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install cpp-httplib` (dependencies first) | `oss-get remove cpp-httplib` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`cpp-httplib-dev` the same way, by its own name (`apk add cpp-httplib-dev`, `oss-get install cpp-httplib-dev`, by hand with its own file and list `cpp-httplib-dev.list`); remove it before `cpp-httplib`, which it needs.

```sh
# on the QNX target, as root
apk add cpp-httplib cpp-httplib-dev
apk add qnx-test-cpp-httplib && /usr/local/bin/qnx-port-tests/test_cpp_httplib    # its on-target test, from tests-8.0.6-<arch>
apk del cpp-httplib cpp-httplib-dev qnx-test-cpp-httplib
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/cpp-httplib.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/cpp-httplib.list
rm var/lib/manual/cpp-httplib.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild cpp-httplib` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (4 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild openssl zlib brotli zstd
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v0.73.0 --recurse-submodules --shallow-submodules \
    https://github.com/yhirose/cpp-httplib.git src/cpp-httplib
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/cpp-httplib -B build/$QNX_ARCH/cpp-httplib -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DHTTPLIB_COMPILE=ON \
      -DHTTPLIB_SHARED=ON \
      -DHTTPLIB_REQUIRE_OPENSSL=ON \
      -DHTTPLIB_REQUIRE_ZLIB=ON \
      -DHTTPLIB_REQUIRE_BROTLI=ON \
      -DHTTPLIB_REQUIRE_ZSTD=ON \
      -DHTTPLIB_TEST=OFF \
      -DPython3_EXECUTABLE=/usr/bin/python3
cmake --build build/$QNX_ARCH/cpp-httplib -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/cpp-httplib
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- cpp-httplib: HTTP/HTTPS client and server for C++, with WebSocket and server-sent events. Built as a shared library (HTTPLIB_COMPILE), as the Linux distributions do: the header is split into declarations and one compiled source, so programs compile quickly and share the TLS code. The soname carries the minor version: upstream changes the ABI with each 0.x. TLS (OpenSSL), gzip, Brotli and Zstandard are on; each is a public requirement of the httplib::httplib CMake target.
- zstd's CMake package has zstd::libzstd stand for the static library when both are installed; the shared one keeps its symbols out of this library.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH cpp-httplib`.

### 5. What it installs

11 files under `/usr/local`: 3 shared-library entries, 1 headers.

```
/usr/local/lib/libcpp-httplib.so
/usr/local/lib/libcpp-httplib.so.0.73
/usr/local/lib/libcpp-httplib.so.0.73.0
```

The complete list is `stage/<arch>/.manifest/cpp-httplib` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa cpp-httplib
ls dists/8.0/*/ | grep '^cpp-httplib-'
```

This writes `cpp-httplib-<ver>-r0.tar.gz` (run time) and `cpp-httplib-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add cpp-httplib
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/cpp-httplib-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/cpp-httplib-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_cpp_httplib`](../../tests/src/) links cpp-httplib the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-cpp-httplib`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-cpp-httplib
/usr/local/bin/qnx-port-tests/test_cpp_httplib
```

```
== cpp-httplib ==
  ok   ...
PASS cpp-httplib
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_cpp_httplib` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_cpp_httplib`](../../tests/src/) -- a program linked against cpp-httplib the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - server bound to a free port
   - GET /add?a=40&b=2 -> 42
   - route with a regular expression
   - POST: body and response header
   - unknown path: 404
   - range request: 206, 10 bytes
   -   and unpacked by the client
   - read timeout after 0.3 s
   - no answer once the server has stopped
   - TLS client object (OpenSSL) is valid

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cpp-httplib 0.73.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/cpp-httplib-0.73.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cpp-httplib 0.73.0-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/cpp-httplib-0.73.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cpp-httplib 0.73.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/cpp-httplib-0.73.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cpp-httplib 0.73.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/cpp-httplib-0.73.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.73.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add cpp-httplib=<version>`), sources in `ported/cpp-httplib/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates cpp-httplib`; port one with `scripts/port-update cpp-httplib`.

<details><summary>recipe.sh</summary>

```bash
# cpp-httplib: HTTP/HTTPS client and server for C++, with WebSocket and
# server-sent events. Built as a shared library (HTTPLIB_COMPILE), as the Linux
# distributions do: the header is split into declarations and one compiled
# source, so programs compile quickly and share the TLS code. The soname
# carries the minor version: upstream changes the ABI with each 0.x.
# TLS (OpenSSL), gzip, Brotli and Zstandard are on; each is a public
# requirement of the httplib::httplib CMake target.
VERSION=0.73.0; GIT=https://github.com/yhirose/cpp-httplib.git; REF=v0.73.0
DEPS="openssl zlib brotli zstd"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DHTTPLIB_COMPILE=ON -DHTTPLIB_SHARED=ON
                   -DHTTPLIB_REQUIRE_OPENSSL=ON -DHTTPLIB_REQUIRE_ZLIB=ON
                   -DHTTPLIB_REQUIRE_BROTLI=ON -DHTTPLIB_REQUIRE_ZSTD=ON
                   -DHTTPLIB_TEST=OFF -DPython3_EXECUTABLE=/usr/bin/python3 )
# zstd's CMake package has zstd::libzstd stand for the static library when both
# are installed; the shared one keeps its symbols out of this library.
do_patch() { sed -i 's/:zstd::libzstd>/:zstd::libzstd_shared>/' "$SRCROOT/CMakeLists.txt" && grep -q 'zstd::libzstd_shared' "$SRCROOT/CMakeLists.txt"; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
