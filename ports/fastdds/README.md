# fastdds 2.14.8

> eProsima Fast DDS, C++ implementation of the OMG DDS standard

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/eProsima/Fast-DDS.git (tag `v2.14.8`) |
| Build system | CMake |
| QNX patches | 4 |
| Build dependencies | [`fastcdr`](../fastcdr/) [`foonathan_memory`](../foonathan_memory/) [`tinyxml2`](../tinyxml2/) [`openssl`](../openssl/) |
| Run-time dependencies | [`fastcdr`](../fastcdr/) [`foonathan_memory`](../foonathan_memory/) [`openssl`](../openssl/) [`tinyxml2`](../tinyxml2/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_fastdds`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `fastdds` (programs, shared libraries, run-time data) and `fastdds-dev` (headers, pkg-config/CMake files, static libraries; needs `fastdds`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`fastdds`](https://openqnx.github.io/oss/package/x86_64/fastdds.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/fastdds.html)) · [`fastdds-dev`](https://openqnx.github.io/oss/package/x86_64/fastdds-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/fastdds-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add fastdds` (dependencies come along); one version: `apk add fastdds=<version>` | `apk del fastdds` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install fastdds` (dependencies first) | `oss-get remove fastdds` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`fastdds-dev` the same way, by its own name (`apk add fastdds-dev`, `oss-get install fastdds-dev`, by hand with its own file and list `fastdds-dev.list`); remove it before `fastdds`, which it needs.

```sh
# on the QNX target, as root
apk add fastdds fastdds-dev
apk add qnx-test-fastdds && /usr/local/bin/qnx-port-tests/test_fastdds    # its on-target test, from tests-8.0.6-<arch>
apk del fastdds fastdds-dev qnx-test-fastdds
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/fastdds.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/fastdds.list
rm var/lib/manual/fastdds.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild fastdds` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild fastcdr foonathan_memory tinyxml2 openssl
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v2.14.8 --recurse-submodules --shallow-submodules \
    https://github.com/eProsima/Fast-DDS.git src/fastdds
```

### 3. Apply the QNX patches

4 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/fastdds < ports/fastdds/patches/0001-qnx-threadctl-affinity.patch
patch -p1 -d src/fastdds < ports/fastdds/patches/0002-qnx-no-inotify-filewatch.patch
patch -p1 -d src/fastdds < ports/fastdds/patches/0003-asio-qnx-no-sa-restart.patch
patch -p1 -d src/fastdds < ports/fastdds/patches/0004-security-openssl-4-const-x509-name.patch
```

**[`0001-qnx-threadctl-affinity.patch`](patches/0001-qnx-threadctl-affinity.patch)** — Fast DDS: thread affinity on QNX.

> In 2.14.8 the pthread threading code has its own QNX branches: it leaves
> out glibc's <sys/sysinfo.h> and the Linux-only SCHED_BATCH/SCHED_IDLE, and it
> only logs "Setting thread affinity not supported on QNX" when an affinity
> mask is configured. QNX does support it: a thread's affinity is its runmask,
> a plain bitmask of CPUs set with ThreadCtl(_NTO_TCTL_RUNMASK) -- the same
> shape as Fast DDS's affinity_mask, so the mask maps across directly. The CPU
> count for the validity check comes from sysconf(_SC_NPROCESSORS_CONF).
> (Rebased onto 2.14.8: the include and SCHED_* parts of the 2.14.4 patch are
> upstream now.)

Touches: `src/cpp/utils/threading/threading_pthread.ipp` · Upstream status: QNX-specific

**[`0002-qnx-no-inotify-filewatch.patch`](patches/0002-qnx-no-inotify-filewatch.patch)** — Fast DDS: no inotify file watch on QNX.

> QNX defines __unix__, but the file-watch backend behind those guards is
> inotify, which QNX lacks. Use the existing no-watch fallback on QNX: XML
> profiles are read once at start-up rather than re-read on change.

Touches: `src/cpp/utils/SystemInfo.cpp`, `thirdparty/filewatch/FileWatch.hpp` · Upstream status: QNX-specific

**[`0003-asio-qnx-no-sa-restart.patch`](patches/0003-asio-qnx-no-sa-restart.patch)** — Fast DDS: the bundled Asio without SA_RESTART on QNX.

> In 2.14.8 the thirdparty/asio submodule is Asio 1.34.2 (another commit than
> 2.14.4's, which built here), and the sources that include <asio.hpp> stop at
> signal_set_base, whose flags use SA_RESTART. QNX 8.0 does not implement
> SA_RESTART (its <signal.h> leaves it out as "not supported yet"). Define the
> flag as 0 there, as ports/boost does for Boost.Asio: a zero bit means "do not
> request restart", which is the behaviour QNX has.

Touches: `thirdparty/asio/asio/include/asio/detail/socket_types.hpp` · Upstream status: QNX-specific

**[`0004-security-openssl-4-const-x509-name.patch`](patches/0004-security-openssl-4-const-x509-name.patch)** — security: keep X509 subject names as const for OpenSSL 4

> OpenSSL 4.0 returns const X509_NAME * from X509_get_subject_name(), and
> the build stopped in PKIDH.cpp ("invalid conversion from 'const
> X509_NAME*' to 'X509_NAME*'", lines 507, 1203, 1515, 1945); FileProvider.cpp
> line 80 has the same assignment. The names are only read
> (X509_NAME_digest, X509_NAME_oneline, X509_NAME_print_ex), and those take
> const X509_NAME * in OpenSSL 1.1.1, 3.x and 4.x, so declaring the local
> pointers const is all that is needed and builds the same against
> OpenSSL 3.5. Checked against the OpenSSL 4.1 headers: the other security,
> access-control, crypto and TLS transport sources need no change
> (Pkcs11Provider takes its OPENSSL_NO_ENGINE path, which 4.x always
> defines; X509_STORE_get0_objects is only deprecated and still exported).
>
> ---

Touches: `src/cpp/security/artifact_providers/FileProvider.cpp`, `src/cpp/security/authentication/PKIDH.cpp` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/fastdds -B build/$QNX_ARCH/fastdds -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DTHIRDPARTY=ON \
      -DCOMPILE_EXAMPLES=OFF \
      -DBUILD_DOCUMENTATION=OFF \
      -DSECURITY=ON \
      -DTHIRDPARTY_Asio=FORCE \
      -DTHIRDPARTY_TinyXML2=OFF \
      -DOPENSSL_ROOT_DIR="$STAGE$PREFIX" \
      -DCMAKE_POSITION_INDEPENDENT_CODE=ON
cmake --build build/$QNX_ARCH/fastdds -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/fastdds
```

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH fastdds`.

### 5. What it installs

458 files under `/usr/local`: 3 shared-library entries, 4 programs, 435 headers.

```
/usr/local/lib/libfastrtps.so
/usr/local/lib/libfastrtps.so.2.14
/usr/local/lib/libfastrtps.so.2.14.8
/usr/local/bin/fast-discovery-server
/usr/local/bin/fast-discovery-server-1.0.1
/usr/local/bin/fastdds
/usr/local/bin/ros-discovery
```

The complete list is `stage/<arch>/.manifest/fastdds` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa fastdds
ls dists/8.0/*/ | grep '^fastdds-'
```

This writes `fastdds-<ver>-r0.tar.gz` (run time) and `fastdds-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add fastdds
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/fastdds-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/fastdds-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_fastdds`](../../tests/src/) links fastdds the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-fastdds`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-fastdds
/usr/local/bin/qnx-port-tests/test_fastdds
```

```
== fastdds ==
  ok   ...
PASS fastdds
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_fastdds` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_fastdds`](../../tests/src/) -- a program linked against fastdds the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - get participant factory
   - create participant on domain 0
   - domain id readback
   - create publisher
   - create subscriber

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | fastdds 2.14.4-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/fastdds-2.14.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fastdds 2.14.4-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/fastdds-2.14.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fastdds 2.14.4-r1 | ✅ PASS | 2026-11-22 | [log](../../tests/logs/8.0.6/aarch64le/fastdds-2.14.4-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fastdds 2.14.4-r3 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/fastdds-2.14.4-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fastdds 2.14.4-r4 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/fastdds-2.14.4-r4.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fastdds 2.14.4-r5 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/fastdds-2.14.4-r5.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fastdds 2.14.8-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/fastdds-2.14.8-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fastdds 2.14.8-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/fastdds-2.14.8-r1.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | fastdds 2.14.4-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/fastdds-2.14.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fastdds 2.14.4-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/fastdds-2.14.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fastdds 2.14.4-r1 | ✅ PASS | 2026-11-22 | [log](../../tests/logs/8.0.6/x86_64/fastdds-2.14.4-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fastdds 2.14.4-r2 | ✅ PASS | 2026-11-23 | [log](../../tests/logs/8.0.6/x86_64/fastdds-2.14.4-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fastdds 2.14.4-r3 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/fastdds-2.14.4-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fastdds 2.14.4-r4 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/fastdds-2.14.4-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fastdds 2.14.4-r5 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/fastdds-2.14.4-r5.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fastdds 2.14.8-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/fastdds-2.14.8-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fastdds 2.14.8-r1 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/fastdds-2.14.8-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.14.8**. Kept from earlier: `2.14.4` ([recipe and patches](versions/2.14.4/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add fastdds=<version>`), sources in `ported/fastdds/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates fastdds`; port one with `scripts/port-update fastdds`.

<details><summary>recipe.sh</summary>

```bash
VERSION=2.14.8; GIT=https://github.com/eProsima/Fast-DDS.git; REF=v2.14.8
DEPS="fastcdr foonathan_memory tinyxml2 openssl"
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DTHIRDPARTY=ON -DCOMPILE_EXAMPLES=OFF
                   -DBUILD_DOCUMENTATION=OFF -DSECURITY=ON
                   -DTHIRDPARTY_Asio=FORCE -DTHIRDPARTY_TinyXML2=OFF
                   -DOPENSSL_ROOT_DIR="$STAGE$PREFIX"
                   -DCMAKE_POSITION_INDEPENDENT_CODE=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
