# cpuinfo 0-git-20260730

> C library for detecting CPU features relevant to performance tuning

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/pytorch/cpuinfo.git |
| Build system | CMake |
| QNX patches | 3 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_cpuinfo`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `cpuinfo` (programs, shared libraries, run-time data) and `cpuinfo-dev` (headers, pkg-config/CMake files, static libraries; needs `cpuinfo`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`cpuinfo`](https://openqnx.github.io/oss/package/x86_64/cpuinfo.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/cpuinfo.html)) · [`cpuinfo-dev`](https://openqnx.github.io/oss/package/x86_64/cpuinfo-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/cpuinfo-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add cpuinfo` (dependencies come along); one version: `apk add cpuinfo=<version>` | `apk del cpuinfo` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install cpuinfo` (dependencies first) | `oss-get remove cpuinfo` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`cpuinfo-dev` the same way, by its own name (`apk add cpuinfo-dev`, `oss-get install cpuinfo-dev`, by hand with its own file and list `cpuinfo-dev.list`); remove it before `cpuinfo`, which it needs.

```sh
# on the QNX target, as root
apk add cpuinfo cpuinfo-dev
apk add qnx-test-cpuinfo && /usr/local/bin/qnx-port-tests/test_cpuinfo    # its on-target test, from tests-8.0.6-<arch>
apk del cpuinfo cpuinfo-dev qnx-test-cpuinfo
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/cpuinfo.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/cpuinfo.list
rm var/lib/manual/cpuinfo.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild cpuinfo` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

No other component has to be built first.

### 2. Get the upstream source

```bash
git clone --depth 1 --recurse-submodules --shallow-submodules \
    https://github.com/pytorch/cpuinfo.git src/cpuinfo
```

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/cpuinfo < ports/cpuinfo/patches/0001-qnx-layer.patch
patch -p1 -d src/cpuinfo < ports/cpuinfo/patches/0002-qnx-x86-avx2-fma3-from-cpuid.patch
patch -p1 -d src/cpuinfo < ports/cpuinfo/patches/0003-qnx-topology-and-current-cpu.patch
```

**[`0001-qnx-layer.patch`](patches/0001-qnx-layer.patch)** — cpuinfo: a QNX layer

> cpuinfo has no QNX support: on QNX it builds as an "unsupported platform",
> cpuinfo_initialize() always fails, and XNNPACK and ruy then cannot detect
> the processor.
>
> This is the QNX layer of qnx-ports/build-files (ports/pytorch/patches/
> v2.3.1/cpuinfo.patch, revision 6f1507550d656edafbf8bcc826a196da1b00c459,
> where the reasons for the individual changes are recorded), in the form
> ports/executorch carries and regenerated against the cpuinfo commit
> TensorFlow Lite 2.22.1 pins (8ce83db8); the changes are the same:
> - src/qnx/api.c describes the processors, the core and the caches from the
>   system page;
> - src/api.c and src/init.c hand out its tables on QNX;
> - the feature queries of include/cpuinfo.h do not read cpuinfo_isa there (the
>   layer does not fill it, and on ARM nothing defines it): they answer from
>   the system page, with a constant, or "absent";
> - CMakeLists.txt accepts QNX and compiles the layer.

Touches: `CMakeLists.txt`, `include/cpuinfo.h`, `src/api.c`, `src/init.c`, `src/qnx/api.c`, `src/qnx/api.h` · Upstream status: QNX-specific

**[`0002-qnx-x86-avx2-fma3-from-cpuid.patch`](patches/0002-qnx-x86-avx2-fma3-from-cpuid.patch)** — cpuinfo: on QNX x86_64, take AVX2 and FMA3 from CPUID

> The QNX layer answers cpuinfo_has_x86_avx2() and cpuinfo_has_x86_fma3() with
> a constant "true" on every x86_64 system. XNNPACK chooses its micro-kernels
> from these answers when it initialises, so on a processor without AVX2 or
> FMA3 (an older or low-power CPU, or an emulated one) the XNNPACK delegate
> would run AVX2/FMA3 code and the process would end with an illegal
> instruction.
>
> The layer already runs CPUID for the processor signature and the cache
> sizes. Read the two feature bits there as well (FMA3: leaf 1 ECX bit 12,
> AVX2: leaf 7 subleaf 0 EBX bit 5), valid only when the system page reports
> AVX as usable, which is what cpuinfo_has_x86_avx() answers from. Before
> cpuinfo_initialize() both read as absent.

Touches: `include/cpuinfo.h`, `src/qnx/api.c` · Upstream status: QNX-specific

**[`0003-qnx-topology-and-current-cpu.patch`](patches/0003-qnx-topology-and-current-cpu.patch)** — QNX: fill in the cluster, package, cache counts and the current processor.

> The QNX layer left the cluster and package descriptions empty (TODO) and the
> cache counts at zero, so cpuinfo_get_package(0) reported no processors and
> cpuinfo_get_l1d_caches_count() returned 0 although the caches were filled in;
> cpuinfo_get_current_processor() returned NULL. Describe the one cluster and
> package the layer assumes, count the detected caches, and map the calling
> thread to its processor with SchedGetCpuNum().

Touches: `src/api.c`, `src/qnx/api.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/cpuinfo -B build/$QNX_ARCH/cpuinfo -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DCPUINFO_BUILD_TOOLS=OFF \
      -DCPUINFO_BUILD_UNIT_TESTS=OFF \
      -DCPUINFO_BUILD_MOCK_TESTS=OFF \
      -DCPUINFO_BUILD_BENCHMARKS=OFF \
      -DCPUINFO_LIBRARY_TYPE=shared \
      -DCMAKE_POSITION_INDEPENDENT_CODE=ON
cmake --build build/$QNX_ARCH/cpuinfo -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/cpuinfo
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- pytorch/cpuinfo has no releases; pinned to the commit TensorFlow Lite 2.22.1 uses (ports/tensorflow-lite), together with pthreadpool and xnnpack. patches/: the QNX layer (cpuinfo has none), from qnx-ports.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH cpuinfo`.

### 5. What it installs

6 files under `/usr/local`, 1 headers.

The complete list is `stage/<arch>/.manifest/cpuinfo` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa cpuinfo
ls dists/8.0/*/ | grep '^cpuinfo-'
```

This writes `cpuinfo-<ver>-r0.tar.gz` (run time) and `cpuinfo-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add cpuinfo
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/cpuinfo-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/cpuinfo-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_cpuinfo`](../../tests/src/) links cpuinfo the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-cpuinfo`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-cpuinfo
/usr/local/bin/qnx-port-tests/test_cpuinfo
```

```
== cpuinfo ==
  ok   ...
PASS cpuinfo
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_cpuinfo` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_cpuinfo`](../../tests/src/) -- a program linked against cpuinfo the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - cpuinfo_initialize
   - processor count = syspage num_cpu
   - processor count = sysconf(_SC_NPROCESSORS_ONLN)
   - 1 <= packages <= clusters <= cores <= processors
   - package 0 has processors
   - processors of all packages add up
   - every processor has a core, cluster and package
   - current processor is one of them
   - x86_64: SSE2 and RDTSC
   - aarch64: NEON (Advanced SIMD)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | cpuinfo 0_git20240417-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/cpuinfo-0_git20240417-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | cpuinfo 0_git20240417-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/cpuinfo-0_git20240417-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cpuinfo 0_git20240417-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/cpuinfo-0_git20240417-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cpuinfo 0_git20240417-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/cpuinfo-0_git20240417-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cpuinfo 0_git20260730-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/cpuinfo-0_git20260730-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | cpuinfo 0_git20240417-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/cpuinfo-0_git20240417-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | cpuinfo 0_git20240417-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/cpuinfo-0_git20240417-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cpuinfo 0_git20240417-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/cpuinfo-0_git20240417-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cpuinfo 0_git20240417-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/cpuinfo-0_git20240417-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cpuinfo 0_git20260730-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/cpuinfo-0_git20260730-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0-git-20260730**. Kept from earlier: `0-git-20240417` ([recipe and patches](versions/0-git-20240417/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add cpuinfo=<version>`), sources in `ported/cpuinfo/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates cpuinfo`; port one with `scripts/port-update cpuinfo`.

<details><summary>recipe.sh</summary>

```bash
# pytorch/cpuinfo has no releases; pinned to the commit TensorFlow Lite 2.22.1
# uses (ports/tensorflow-lite), together with pthreadpool and xnnpack. patches/:
# the QNX layer (cpuinfo has none), from qnx-ports.
VERSION=0-git-20260730; GIT=https://github.com/pytorch/cpuinfo.git; COMMIT=8ce83db858065145192c97af90cb668ad72a12e9
CMAKE_ARGS_EXTRA=( -DCPUINFO_BUILD_TOOLS=OFF -DCPUINFO_BUILD_UNIT_TESTS=OFF -DCPUINFO_BUILD_MOCK_TESTS=OFF
                   -DCPUINFO_BUILD_BENCHMARKS=OFF -DCPUINFO_LIBRARY_TYPE=shared -DCMAKE_POSITION_INDEPENDENT_CODE=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
