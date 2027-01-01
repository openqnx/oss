# libgit2 2.0.0

> Portable C library implementing the Git core methods

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/libgit2/libgit2.git (tag `v2.0.0`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`openssl`](../openssl/) [`zlib`](../zlib/) [`pcre2`](../pcre2/) |
| Run-time dependencies | [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libgit2`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libgit2` (programs, shared libraries, run-time data) and `libgit2-dev` (headers, pkg-config/CMake files, static libraries; needs `libgit2`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libgit2`](https://openqnx.github.io/oss/package/x86_64/libgit2.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libgit2.html)) · [`libgit2-dev`](https://openqnx.github.io/oss/package/x86_64/libgit2-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libgit2-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libgit2` (dependencies come along); one version: `apk add libgit2=<version>` | `apk del libgit2` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libgit2` (dependencies first) | `oss-get remove libgit2` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libgit2-dev` the same way, by its own name (`apk add libgit2-dev`, `oss-get install libgit2-dev`, by hand with its own file and list `libgit2-dev.list`); remove it before `libgit2`, which it needs.

```sh
# on the QNX target, as root
apk add libgit2 libgit2-dev
apk add qnx-test-libgit2 && /usr/local/bin/qnx-port-tests/test_libgit2    # its on-target test, from tests-8.0.6-<arch>-l
apk del libgit2 libgit2-dev qnx-test-libgit2
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libgit2.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libgit2.list
rm var/lib/manual/libgit2.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libgit2` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild openssl zlib pcre2
```

<details><summary>Full build chain (4)</summary>

[`bzip2`](../bzip2/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v2.0.0 --recurse-submodules --shallow-submodules \
    https://github.com/libgit2/libgit2.git src/libgit2
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/libgit2 < ports/libgit2/patches/0001-qnx-build-as-c99.patch
```

**[`0001-qnx-build-as-c99.patch`](patches/0001-qnx-build-as-c99.patch)** — Build as C99 on QNX.

> libgit2 builds as C90 (CMAKE_C_STANDARD 90, and C_STANDARD 90 on the
> libgit2package target), so CMake passes -std=c90. QNX's <time.h>,
> <stdlib.h> and <sys/process.h> declare static inline helpers, and every
> file fails with "unknown type name 'inline'". Use C99 on QNX only, the
> way upstream already does for Android.

Touches: `CMakeLists.txt`, `src/libgit2/CMakeLists.txt` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/libgit2 -B build/$QNX_ARCH/libgit2 -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DBUILD_TESTS=OFF \
      -DBUILD_CLI=OFF \
      -DUSE_SSH=OFF \
      -DUSE_HTTPS=OpenSSL \
      -DUSE_REGEX=pcre2 \
      -DUSE_HTTP_PARSER=builtin \
      -DUSE_AUTH_NEGOTIATE=OFF \
      -DUSE_AUTH_NTLM=OFF
cmake --build build/$QNX_ARCH/libgit2 -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/libgit2
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- 2.0 renamed three options: REGEX_BACKEND -> USE_REGEX, USE_NTLMCLIENT -> USE_AUTH_NTLM, USE_GSSAPI -> USE_AUTH_NEGOTIATE. The old names are still read as a fallback; the recipe uses the names this version documents. USE_HTTPS=OpenSSL       TLS (and with it SHA-256) from the openssl component USE_REGEX=pcre2         the pcre2 component, not the bundled copy USE_HTTP_PARSER=builtin no separate parser library USE_SSH=OFF, USE_AUTH_NTLM=OFF, USE_AUTH_NEGOTIATE=OFF no libssh2, NTLM or GSSAPI dependency BUILD_TESTS/BUILD_CLI   the library only

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libgit2`.

### 5. What it installs

101 files under `/usr/local`: 3 shared-library entries, 93 headers.

```
/usr/local/lib/libgit2.so
/usr/local/lib/libgit2.so.2.0
/usr/local/lib/libgit2.so.2.0.0
```

The complete list is `stage/<arch>/.manifest/libgit2` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libgit2
ls dists/8.0/*/ | grep '^libgit2-'
```

This writes `libgit2-<ver>-r0.tar.gz` (run time) and `libgit2-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libgit2
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libgit2-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libgit2-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libgit2`](../../tests/src/) links libgit2 the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libgit2`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libgit2
/usr/local/bin/qnx-port-tests/test_libgit2
```

```
== libgit2 ==
  ok   ...
PASS libgit2
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libgit2` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libgit2`](../../tests/src/) -- a program linked against libgit2 the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - init
   - repository init
   - commit
   - read commit
   - HTTPS transport (OpenSSL)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libgit2 1.8.4-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/libgit2-1.8.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgit2 1.8.4-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/libgit2-1.8.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgit2 1.9.7-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/libgit2-1.9.7-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgit2 1.9.7-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/libgit2-1.9.7-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgit2 1.9.7-r2 | ✅ PASS | 2026-12-17 | [log](../../tests/logs/8.0.6/aarch64le/libgit2-1.9.7-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgit2 1.9.7-r3 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/libgit2-1.9.7-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgit2 2.0.0-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/libgit2-2.0.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgit2 2.0.0-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/libgit2-2.0.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgit2 2.0.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libgit2-2.0.0-r2.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libgit2 1.8.4-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/libgit2-1.8.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgit2 1.8.4-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/libgit2-1.8.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgit2 1.9.7-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/libgit2-1.9.7-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgit2 1.9.7-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/libgit2-1.9.7-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgit2 1.9.7-r2 | ✅ PASS | 2026-12-17 | [log](../../tests/logs/8.0.6/x86_64/libgit2-1.9.7-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgit2 1.9.7-r3 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/libgit2-1.9.7-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgit2 2.0.0-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/libgit2-2.0.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgit2 2.0.0-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/libgit2-2.0.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libgit2 2.0.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libgit2-2.0.0-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.0.0**. Kept from earlier: `1.8.4` ([recipe and patches](versions/1.8.4/)), `1.9.7` ([recipe and patches](versions/1.9.7/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libgit2=<version>`), sources in `ported/libgit2/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libgit2`; port one with `scripts/port-update libgit2`.

<details><summary>recipe.sh</summary>

```bash
VERSION=2.0.0; GIT=https://github.com/libgit2/libgit2.git; REF=v2.0.0
DEPS="openssl zlib pcre2"
# 2.0 renamed three options: REGEX_BACKEND -> USE_REGEX, USE_NTLMCLIENT ->
# USE_AUTH_NTLM, USE_GSSAPI -> USE_AUTH_NEGOTIATE. The old names are still
# read as a fallback; the recipe uses the names this version documents.
#  USE_HTTPS=OpenSSL       TLS (and with it SHA-256) from the openssl component
#  USE_REGEX=pcre2         the pcre2 component, not the bundled copy
#  USE_HTTP_PARSER=builtin no separate parser library
#  USE_SSH=OFF, USE_AUTH_NTLM=OFF, USE_AUTH_NEGOTIATE=OFF
#                          no libssh2, NTLM or GSSAPI dependency
#  BUILD_TESTS/BUILD_CLI   the library only
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DBUILD_TESTS=OFF -DBUILD_CLI=OFF -DUSE_SSH=OFF
                   -DUSE_HTTPS=OpenSSL -DUSE_REGEX=pcre2 -DUSE_HTTP_PARSER=builtin
                   -DUSE_AUTH_NEGOTIATE=OFF -DUSE_AUTH_NTLM=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
