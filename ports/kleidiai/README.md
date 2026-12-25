# kleidiai 1.35.0

> Arm micro-kernels for AI workloads (matrix multiplication, packing)

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/ARM-software/kleidiai.git (tag `v1.35.0`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_kleidiai`](../../tests/src/) |

## Install and remove on a target

Not published as a package yet: build it as below, then `scripts/qnxpkg` makes `kleidiai` and `kleidiai-dev`, which install and remove like every other package ([INSTALL.md](../../INSTALL.md), [docs/packages.md](../../docs/packages.md)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild kleidiai` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v1.35.0 --recurse-submodules --shallow-submodules \
    https://github.com/ARM-software/kleidiai.git src/kleidiai
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/kleidiai < ports/kleidiai/patches/0001-gcc12-ice-no-tree-vectorize.patch
```

**[`0001-gcc12-ice-no-tree-vectorize.patch`](patches/0001-gcc12-ice-no-tree-vectorize.patch)** — Build kai_lhs_quant_pack_qai8dxp_bf16_neon.c without auto-vectorisation on GCC 12.

> The QNX SDP 8.0 compiler is GCC 12.2. At -O3 it fails on this file with
> "internal compiler error: in vect_transform_reduction, at
> tree-vect-loop.cc:7457" (GIMPLE pass: vect), in the scalar loops of
> kai_run_lhs_quant_pack_qai8dxp_bf16_neon that finish the per-row minimum
> and maximum. The kernel itself is NEON intrinsics; -fno-tree-vectorize for
> this one file, and only for GCC older than 13, keeps the compiler from
> vectorising those few remaining scalar loops; what they compute is unchanged.

Touches: `CMakeLists.txt` · Upstream status: Inappropriate [works around a defect of an old compiler]

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/kleidiai -B build/$QNX_ARCH/kleidiai -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DKLEIDIAI_BUILD_TESTS=OFF \
      -DKLEIDIAI_BUILD_BENCHMARK=OFF \
      -DBUILD_SHARED_LIBS=ON
cmake --build build/$QNX_ARCH/kleidiai -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/kleidiai
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- kleidiai: Arm's micro-kernels for AI workloads (matrix multiplication with quantized and floating-point operands, packing routines) in C and assembly, the kernels that frameworks such as XNNPACK, LiteRT and llama.cpp call on Arm CPUs. Ported by request; see ports/kleidiai/README.md. Arm only (its kernels are AArch64 NEON/SVE/SME code), so aarch64le only. Upstream's unit tests are left out: their CPU-feature check reads Linux's getauxval/hwcaps and has no QNX branch; tests/src/test_kleidiai.c checks a NEON kernel against a plain C reference instead.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH kleidiai`.

### 5. What it installs

226 files under `/usr/local`: 1 shared-library entries, 221 headers.

```
/usr/local/lib/libkleidiai.so
```

The complete list is `stage/<arch>/.manifest/kleidiai` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa kleidiai
ls dists/8.0/*/ | grep '^kleidiai-'
```

This writes `kleidiai-<ver>-r0.tar.gz` (run time) and `kleidiai-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add kleidiai
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/kleidiai-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/kleidiai-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_kleidiai`](../../tests/src/) links kleidiai the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-kleidiai`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-kleidiai
/usr/local/bin/qnx-port-tests/test_kleidiai
```

```
== kleidiai ==
  ok   ...
PASS kleidiai
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_kleidiai` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_kleidiai`](../../tests/src/) -- a program linked against kleidiai the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - kernel reports its 8x1 packing
   - packed right-hand matrix allocated
   - 13x21 * 21x19 + bias equals the C reference (max error < 1e-3)
   - results are clamped to [-1, 2]

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | kleidiai 1.9.0-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/kleidiai-1.9.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | kleidiai 1.9.0-r1 | ✅ PASS | 2026-12-05 | [log](../../tests/logs/8.0.6/aarch64le/kleidiai-1.9.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | kleidiai 1.35.0-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/kleidiai-1.35.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.35.0**. Kept from earlier: `1.9.0` ([recipe and patches](versions/1.9.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add kleidiai=<version>`), sources in `ported/kleidiai/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates kleidiai`; port one with `scripts/port-update kleidiai`.

<details><summary>recipe.sh</summary>

```bash
# kleidiai: Arm's micro-kernels for AI workloads (matrix multiplication with
# quantized and floating-point operands, packing routines) in C and assembly,
# the kernels that frameworks such as XNNPACK, LiteRT and llama.cpp call on
# Arm CPUs. Ported by request; see ports/kleidiai/README.md.
# Arm only (its kernels are AArch64 NEON/SVE/SME code), so aarch64le only.
# Upstream's unit tests are left out: their CPU-feature check reads Linux's
# getauxval/hwcaps and has no QNX branch; tests/src/test_kleidiai.c checks a
# NEON kernel against a plain C reference instead.
VERSION=1.35.0; GIT=https://github.com/ARM-software/kleidiai.git; REF=v1.35.0
DEPS=""
BUILDSYS=cmake
ARCHES_SUPPORTED="aarch64le"
CMAKE_ARGS_EXTRA=( -DKLEIDIAI_BUILD_TESTS=OFF -DKLEIDIAI_BUILD_BENCHMARK=OFF -DBUILD_SHARED_LIBS=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
