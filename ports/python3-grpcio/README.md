# python3-grpcio 1.86.1

> gRPC for Python: HTTP/2-based RPC framework (channels, servers, asyncio API)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/2a/74/da73092a5af63c4b799df7c4062f6523b1a0a934fccdede1cbc2c0445a31/grpcio-1.86.1.tar.gz |
| SHA-256 | `46458eb6eb1e12552f14fd6ef2d69cab1829828072553d41feb0ba4ec0128ce8` |
| Build system | custom (see recipe) |
| QNX patches | 3 |
| Build dependencies | [`python3`](../python3/) [`python3-typing-extensions`](../python3-typing-extensions/) [`zlib`](../zlib/) [`openssl`](../openssl/) [`c-ares`](../c-ares/) [`re2`](../re2/) [`abseil`](../abseil/) |
| Run-time dependencies | [`abseil`](../abseil/) [`c-ares`](../c-ares/) [`openssl`](../openssl/) [`re2`](../re2/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_grpcio`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-grpcio`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-grpcio`](https://openqnx.github.io/oss/package/x86_64/python3-grpcio.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-grpcio.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-grpcio` (dependencies come along); one version: `apk add python3-grpcio=<version>` | `apk del python3-grpcio` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-grpcio` (dependencies first) | `oss-get remove python3-grpcio` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-grpcio && /usr/local/bin/qnx-port-tests/test_python3_grpcio    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-grpcio qnx-test-python3-grpcio
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-grpcio.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-grpcio.list
rm var/lib/manual/python3-grpcio.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-grpcio` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild python3 python3-typing-extensions zlib openssl c-ares re2 abseil
```

<details><summary>Full build chain (19)</summary>

[`abseil`](../abseil/) [`bzip2`](../bzip2/) [`c-ares`](../c-ares/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-typing-extensions`](../python3-typing-extensions/) [`re2`](../re2/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/2a/74/da73092a5af63c4b799df7c4062f6523b1a0a934fccdede1cbc2c0445a31/grpcio-1.86.1.tar.gz
mkdir -p dist src/python3-grpcio
curl -fL -o dist/$(basename $URL) $URL
echo "46458eb6eb1e12552f14fd6ef2d69cab1829828072553d41feb0ba4ec0128ce8  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-grpcio --strip-components=1
```

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-grpcio < ports/python3-grpcio/patches/0001-qnx-platform-socket-support.patch
patch -p1 -d src/python3-grpcio < ports/python3-grpcio/patches/0002-tsi-openssl-4-const-subject-name.patch
patch -p1 -d src/python3-grpcio < ports/python3-grpcio/patches/0003-setup-system-libraries-prefix.patch
```

**[`0001-qnx-platform-socket-support.patch`](patches/0001-qnx-platform-socket-support.patch)** — gRPC core: QNX platform definition for the POSIX socket code

> The extension module compiles gRPC core from this source tree. Without a
> GPR_<platform> symbol the sockaddr and iomgr headers do not treat QNX as
> POSIX and every socket type is undeclared. Define GPR_QNX and select the
> features SDP 8.0 has (getifaddrs, AF_UNIX, SO_NOSIGPIPE, IPV6_RECVPKTINFO);
> with no native epoll, the poll engine and the pipe wakeup fd are used.
> The same change as in the grpc port (the C++ libraries).

Touches: `include/grpc/event_engine/port.h`, `include/grpc/support/port_platform.h`, `src/core/lib/iomgr/port.h`, `src/core/util/posix/directory_reader.cc` · Upstream status: QNX-specific

**[`0002-tsi-openssl-4-const-subject-name.patch`](patches/0002-tsi-openssl-4-const-subject-name.patch)** — tsi: keep X509_get_subject_name()'s result const (OpenSSL 4)

> OpenSSL 4.0 returns const X509_NAME * from X509_get_subject_name(); storing
> it in a plain X509_NAME * is an error in C++ ("invalid conversion from
> 'const X509_NAME*' to 'X509_NAME*'"). The name is only printed
> (X509_NAME_print_ex takes const since 1.1.0), so declare the local const.
> Builds unchanged against OpenSSL 3. The same change as in the grpc port.
>
> ---

Touches: `src/core/tsi/ssl_transport_security_utils.cc` · Upstream status: Pending

**[`0003-setup-system-libraries-prefix.patch`](patches/0003-setup-system-libraries-prefix.patch)** — setup.py: system libraries from a prefix other than /usr (cross builds)

> GRPC_PYTHON_BUILD_SYSTEM_OPENSSL/ZLIB/CARES/RE2/ABSL take the headers from
> /usr/include and list the abseil libraries from /usr/lib* of the machine
> that runs setup.py. In a cross build those are the build machine's files:
> its headers do not belong on the target compiler's command line, and its
> abseil is not the target's. GRPC_PYTHON_BUILD_SYSTEM_PREFIX names the
> directory to use instead (default /usr, as before).
>
> The system include directory is also moved to the end of the list: it can
> hold other versions of what stays bundled (upb, utf8_range, xxhash), which
> have to be found in this source tree first.
>
> With the system abseil, third_party/abseil-cpp/absl/log/initialize.cc is no
> longer compiled into the module: libabsl_log_initialize provides
> absl::InitializeLog(), and the bundled source need not match the system
> headers.
>
> ---

Touches: `setup.py` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-grpcio; B=build/$QNX_ARCH/python3-grpcio; mkdir -p $B
```

```bash
do_configure() { qnx_py_venv "setuptools>=77.0.1"; }
```

```bash
do_build() {
  rm -rf "$S/build" "$S/pyb"   # setuptools' build tree is in the source: no stale objects
  local f="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS"
  GRPC_PYTHON_BUILD_SYSTEM_OPENSSL=1 GRPC_PYTHON_BUILD_SYSTEM_ZLIB=1 GRPC_PYTHON_BUILD_SYSTEM_CARES=1 \
  GRPC_PYTHON_BUILD_SYSTEM_RE2=1 GRPC_PYTHON_BUILD_SYSTEM_ABSL=1 \
  GRPC_PYTHON_BUILD_SYSTEM_PREFIX="$STAGE$PREFIX" \
  GRPC_PYTHON_BUILD_WITH_CYTHON=0 GRPC_PYTHON_BUILD_EXT_COMPILER_JOBS="$(nproc)" \
  GRPC_PYTHON_CFLAGS="-fvisibility=hidden -fno-wrapv -fno-exceptions" \
  GRPC_PYTHON_LDFLAGS="-Wl,--version-script=$S/src/python/grpcio/cygrpc_exports.lds -lsocket" \
  CFLAGS="$f" CXXFLAGS="-std=gnu++17 $f" LDFLAGS="-L$STAGE$PREFIX/lib -Wl,--as-needed" \
  LDCXXSHARED="q++ -V${QCC_TARGET}_cxx -shared" qnx_py_wheel --skip-dependency-check
}
```

```bash
do_install() {
  qnx_py_install || return 1
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/grpc/_cython/"cygrpc*.so >/dev/null
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- grpcio (module grpc): gRPC for Python -- channels, stubs, servers and the asyncio API (grpc.aio) on top of gRPC core, through the Cython extension grpc._cython.cygrpc. The extension compiles gRPC core from this source distribution (the release has no option to link an installed libgrpc: the module uses core's internal headers), so the QNX changes of the grpc port are repeated here as patches 0001 and 0002. What core depends on is taken from the ported libraries instead of the bundled copies: OpenSSL, zlib, c-ares, RE2 and abseil (GRPC_PYTHON_BUILD_SYSTEM_*); upb, utf8_range, xxhash and address_sorting stay bundled and are hidden in the module (the version script exports PyInit_cygrpc only). - GRPC_PYTHON_BUILD_SYSTEM_PREFIX (patch 0003): the system libraries are in the stage, not in the build machine's /usr. - setup.py looks at the platform Python runs on, which in this cross build is the build machine: GRPC_PYTHON_CFLAGS/LDFLAGS replace the flags it would pick for that (-static-libgcc, -lpthread). libsocket is added: the socket calls are not in libc on QNX. - -std=gnu++17 is on CXXFLAGS only (C sources are compiled too), the standard abseil and the grpc port were built with. - --as-needed: setup.py links every libabsl_*.so it finds. - The Cython output (cygrpc.cpp) is part of the source distribution and is used as it is, so Cython is not installed (--skip-dependency-check: pyproject.toml lists it for builds from git).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-grpcio`.

### 5. What it installs

66 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-grpcio` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-grpcio
ls dists/8.0/*/ | grep '^python3-grpcio-'
```

This writes `python3-grpcio-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-grpcio
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-grpcio-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-grpcio-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_grpcio`](../../tests/src/) links python3-grpcio the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-grpcio`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-grpcio
/usr/local/bin/qnx-port-tests/test_python3_grpcio
```

```
== python3-grpcio ==
  ok   ...
PASS python3-grpcio
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_grpcio` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_grpcio`](../../tests/src/) -- a program linked against python3-grpcio the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - grpc._cython.cygrpc is a compiled extension; the distribution has the module's version
   - the 17 status codes with their numbers
   - a unary call to a server on 127.0.0.1
   - an empty message; all 256 byte values
   - the server sees the client as …
   - the deadline travels with the call (time_remaining on the server)
   - context.abort(): NOT_FOUND with its details
   - set_code/set_details: FAILED_PRECONDITION, details with a non-ASCII character
   - an exception in the handler: UNKNOWN
   - an unknown method and an unknown service: UNIMPLEMENTED
   - a 0.5 s deadline: DEADLINE_EXCEEDED after … s; the server's callback runs
   - a cancelled call: CANCELLED on the client, noticed by the server
   - server streaming: 100 messages in order; an empty stream
   - client streaming
   - bidirectional streaming
   - bidirectional streaming, interleaved: answer by answer
   - a stream aborted by the server: the messages before it, then ABORTED
   - a 3 MiB response
   - a 5 MiB response exceeds the default 4 MiB limit: RESOURCE_EXHAUSTED
   - the limit lifted with a channel option
   - a 5 MiB request is refused by the server
   - gzip and deflate compression of requests, gzip of a response
   - 8 threads make 100 calls each on one channel
   - 200 calls in flight as futures
   - connectivity: …
   - ... and 27 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-grpcio 1.86.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-grpcio-1.86.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-grpcio 1.86.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-grpcio-1.86.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.86.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-grpcio=<version>`), sources in `ported/python3-grpcio/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-grpcio`; port one with `scripts/port-update python3-grpcio`.

<details><summary>recipe.sh</summary>

```bash
# grpcio (module grpc): gRPC for Python -- channels, stubs, servers and
# the asyncio API (grpc.aio) on top of gRPC core, through the Cython
# extension grpc._cython.cygrpc.
# The extension compiles gRPC core from this source distribution (the
# release has no option to link an installed libgrpc: the module uses
# core's internal headers), so the QNX changes of the grpc port are
# repeated here as patches 0001 and 0002. What core depends on is taken
# from the ported libraries instead of the bundled copies: OpenSSL, zlib,
# c-ares, RE2 and abseil (GRPC_PYTHON_BUILD_SYSTEM_*); upb, utf8_range,
# xxhash and address_sorting stay bundled and are hidden in the module (the
# version script exports PyInit_cygrpc only).
#  - GRPC_PYTHON_BUILD_SYSTEM_PREFIX (patch 0003): the system libraries are
#    in the stage, not in the build machine's /usr.
#  - setup.py looks at the platform Python runs on, which in this cross
#    build is the build machine: GRPC_PYTHON_CFLAGS/LDFLAGS replace the
#    flags it would pick for that (-static-libgcc, -lpthread). libsocket
#    is added: the socket calls are not in libc on QNX.
#  - -std=gnu++17 is on CXXFLAGS only (C sources are compiled too), the
#    standard abseil and the grpc port were built with.
#  - --as-needed: setup.py links every libabsl_*.so it finds.
#  - The Cython output (cygrpc.cpp) is part of the source distribution and
#    is used as it is, so Cython is not installed (--skip-dependency-check:
#    pyproject.toml lists it for builds from git).
VERSION=1.86.1
TARBALL=https://files.pythonhosted.org/packages/2a/74/da73092a5af63c4b799df7c4062f6523b1a0a934fccdede1cbc2c0445a31/grpcio-1.86.1.tar.gz
SHA256=46458eb6eb1e12552f14fd6ef2d69cab1829828072553d41feb0ba4ec0128ce8
DEPS="python3 python3-typing-extensions zlib openssl c-ares re2 abseil"
RUNTIME_DEPS="python3 python3-typing-extensions zlib openssl c-ares re2 abseil"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv "setuptools>=77.0.1"; }
do_build() {
  rm -rf "$S/build" "$S/pyb"   # setuptools' build tree is in the source: no stale objects
  local f="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS"
  GRPC_PYTHON_BUILD_SYSTEM_OPENSSL=1 GRPC_PYTHON_BUILD_SYSTEM_ZLIB=1 GRPC_PYTHON_BUILD_SYSTEM_CARES=1 \
  GRPC_PYTHON_BUILD_SYSTEM_RE2=1 GRPC_PYTHON_BUILD_SYSTEM_ABSL=1 \
  GRPC_PYTHON_BUILD_SYSTEM_PREFIX="$STAGE$PREFIX" \
  GRPC_PYTHON_BUILD_WITH_CYTHON=0 GRPC_PYTHON_BUILD_EXT_COMPILER_JOBS="$(nproc)" \
  GRPC_PYTHON_CFLAGS="-fvisibility=hidden -fno-wrapv -fno-exceptions" \
  GRPC_PYTHON_LDFLAGS="-Wl,--version-script=$S/src/python/grpcio/cygrpc_exports.lds -lsocket" \
  CFLAGS="$f" CXXFLAGS="-std=gnu++17 $f" LDFLAGS="-L$STAGE$PREFIX/lib -Wl,--as-needed" \
  LDCXXSHARED="q++ -V${QCC_TARGET}_cxx -shared" qnx_py_wheel --skip-dependency-check
}
do_install() {
  qnx_py_install || return 1
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/grpc/_cython/"cygrpc*.so >/dev/null
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
