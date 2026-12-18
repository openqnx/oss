# faiss 1.16.1

> Similarity search and clustering of dense vectors (CPU)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/facebookresearch/faiss.git (tag `v1.16.1`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`openblas`](../openblas/) [`openmp`](../openmp/) |
| Run-time dependencies | [`openblas`](../openblas/) [`openmp`](../openmp/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_faiss`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `faiss` (programs, shared libraries, run-time data) and `faiss-dev` (headers, pkg-config/CMake files, static libraries; needs `faiss`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`faiss`](https://openqnx.github.io/oss/package/x86_64/faiss.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/faiss.html)) · [`faiss-dev`](https://openqnx.github.io/oss/package/x86_64/faiss-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/faiss-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add faiss` (dependencies come along); one version: `apk add faiss=<version>` | `apk del faiss` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install faiss` (dependencies first) | `oss-get remove faiss` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`faiss-dev` the same way, by its own name (`apk add faiss-dev`, `oss-get install faiss-dev`, by hand with its own file and list `faiss-dev.list`); remove it before `faiss`, which it needs.

```sh
# on the QNX target, as root
apk add faiss faiss-dev
apk add qnx-test-faiss && /usr/local/bin/qnx-port-tests/test_faiss    # its on-target test, from tests-8.0.6-<arch>
apk del faiss faiss-dev qnx-test-faiss
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/faiss.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/faiss.list
rm var/lib/manual/faiss.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild faiss` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (2 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild openblas openmp
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v1.16.1 --recurse-submodules --shallow-submodules \
    https://github.com/facebookresearch/faiss.git src/faiss
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/faiss < ports/faiss/patches/0001-versioned-soname.patch
```

**[`0001-versioned-soname.patch`](patches/0001-versioned-soname.patch)** — Give libfaiss.so a versioned soname.

> The faiss shared library is built without VERSION/SOVERSION, so its
> DT_SONAME is plain libfaiss.so -- the development link. Programs linked
> against it record that name in DT_NEEDED, which the package split puts in
> faiss-dev: an installation with only the run-time package could not load
> them, and two faiss versions could not be told apart. faiss is a C++
> library of classes with virtual functions and public data members and
> makes no ABI promise between minor releases, so the soname carries
> major.minor: libfaiss.so.1.16, with libfaiss.so.1.16.1 the file.

Touches: `faiss/CMakeLists.txt` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/faiss -B build/$QNX_ARCH/faiss -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DFAISS_ENABLE_GPU=OFF \
      -DFAISS_ENABLE_CUVS=OFF \
      -DFAISS_ENABLE_ROCM=OFF \
      -DFAISS_ENABLE_METAL=OFF \
      -DFAISS_ENABLE_MKL=OFF \
      -DFAISS_ENABLE_SVS=OFF \
      -DFAISS_ENABLE_DISK_IVF=OFF \
      -DFAISS_ENABLE_PYTHON=OFF \
      -DFAISS_ENABLE_C_API=OFF \
      -DFAISS_ENABLE_EXTRAS=OFF \
      -DFAISS_USE_LTO=OFF \
      "-DFAISS_OPT_LEVEL=$([ "$QNX_ARCH" = x86_64 ] && echo dd || echo generic)" \
      "-DBLAS_LIBRARIES=$STAGE$PREFIX/lib/libopenblas.so" \
      "-DLAPACK_LIBRARIES=$STAGE$PREFIX/lib/libopenblas.so" \
      -DOpenMP_CXX_FLAGS=-fopenmp \
      -DOpenMP_CXX_LIB_NAMES=omp \
      "-DOpenMP_omp_LIBRARY=$STAGE$PREFIX/lib/libomp.so"
cmake --build build/$QNX_ARCH/faiss -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/faiss
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- faiss: Meta's library for similarity search and clustering of dense vectors -- exact (IndexFlat), inverted-file (IVF), product/scalar quantisation (PQ, SQ), graph (HNSW, NSG) and binary indexes, k-means, PCA, index I/O and the index_factory strings. CPU only (no CUDA/ROCm, no Metal), C++ library libfaiss.so.1.16 (patches/0001 gives it its soname). The Python binding (SWIG) is not built here. BLAS and LAPACK (sgemm_, ssyrk_, sgesvd_, ssyev_, sgeqrf_) come from the openblas component, whose LAPACK is its C translation; named directly, as FindBLAS would otherwise go looking for threaded OpenBLAS variants and MKL. OpenMP: the SDP's GCC has no libgomp, so the code is compiled with -fopenmp (GCC's GOMP_* calls) and linked against libomp of the openmp component, which implements them -- the flags and library are given to FindOpenMP, whose own probe would link with -fopenmp and ask for libgomp. SIMD: on x86_64 one library with runtime dispatch (FAISS_OPT_LEVEL=dd: AVX2 and AVX-512 kernels compiled per file, chosen by CPUID at load time), so it runs on any x86_64 CPU; on aarch64 the NEON kernels, which faiss always compiles there (SVE detection needs getauxval, which only its Linux path has: on QNX it reports no SVE, so SVE is not built).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH faiss`.

### 5. What it installs

222 files under `/usr/local`: 3 shared-library entries, 215 headers.

```
/usr/local/lib/libfaiss.so
/usr/local/lib/libfaiss.so.1.16
/usr/local/lib/libfaiss.so.1.16.1
```

The complete list is `stage/<arch>/.manifest/faiss` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa faiss
ls dists/8.0/*/ | grep '^faiss-'
```

This writes `faiss-<ver>-r0.tar.gz` (run time) and `faiss-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add faiss
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/faiss-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/faiss-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_faiss`](../../tests/src/) links faiss the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-faiss`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-faiss
/usr/local/bin/qnx-port-tests/test_faiss
```

```
== faiss ==
  ok   ...
PASS faiss
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_faiss` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_faiss`](../../tests/src/) -- a program linked against faiss the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - x86_64: built with runtime SIMD dispatch
   - aarch64: static NEON build
   - L2: nearest to the origin are 0, 1, 2
   - L2: squared distances 0, 1, 25
   - range search radius 2 (squared): 2 results
   - remove id 0: the nearest is now the old 1 at distance 1
   - inner product: 2 (6), 1 (1), 0 (0)
   - IndexIDMap: external id 300 at distance 1
   - IVF4 with nprobe 4 returns the brute-force neighbours
   - the neighbours come from clusters 1 and 3
   - index_factory(\"IVF2,Flat\") makes an untrained IndexIVFFlat with 2 lists
   - index written to memory and read back: 200 vectors, finds point 77

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | faiss 1.16.1-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/faiss-1.16.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | faiss 1.16.1-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/faiss-1.16.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.16.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add faiss=<version>`), sources in `ported/faiss/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates faiss`; port one with `scripts/port-update faiss`.

<details><summary>recipe.sh</summary>

```bash
# faiss: Meta's library for similarity search and clustering of dense
# vectors -- exact (IndexFlat), inverted-file (IVF), product/scalar
# quantisation (PQ, SQ), graph (HNSW, NSG) and binary indexes, k-means,
# PCA, index I/O and the index_factory strings. CPU only (no CUDA/ROCm,
# no Metal), C++ library libfaiss.so.1.16 (patches/0001 gives it its soname).
# The Python binding (SWIG) is not built here.
#
# BLAS and LAPACK (sgemm_, ssyrk_, sgesvd_, ssyev_, sgeqrf_) come from the
# openblas component, whose LAPACK is its C translation; named directly, as
# FindBLAS would otherwise go looking for threaded OpenBLAS variants and
# MKL. OpenMP: the SDP's GCC has no libgomp, so the code is compiled with
# -fopenmp (GCC's GOMP_* calls) and linked against libomp of the openmp
# component, which implements them -- the flags and library are given to
# FindOpenMP, whose own probe would link with -fopenmp and ask for libgomp.
#
# SIMD: on x86_64 one library with runtime dispatch (FAISS_OPT_LEVEL=dd:
# AVX2 and AVX-512 kernels compiled per file, chosen by CPUID at load
# time), so it runs on any x86_64 CPU; on aarch64 the NEON kernels, which
# faiss always compiles there (SVE detection needs getauxval, which only
# its Linux path has: on QNX it reports no SVE, so SVE is not built).
VERSION=1.16.1; GIT=https://github.com/facebookresearch/faiss.git; REF=v1.16.1
DEPS="openblas openmp"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=(
  -DBUILD_SHARED_LIBS=ON
  -DFAISS_ENABLE_GPU=OFF -DFAISS_ENABLE_CUVS=OFF -DFAISS_ENABLE_ROCM=OFF -DFAISS_ENABLE_METAL=OFF
  -DFAISS_ENABLE_MKL=OFF -DFAISS_ENABLE_SVS=OFF -DFAISS_ENABLE_DISK_IVF=OFF
  -DFAISS_ENABLE_PYTHON=OFF -DFAISS_ENABLE_C_API=OFF -DFAISS_ENABLE_EXTRAS=OFF
  -DFAISS_USE_LTO=OFF
  "-DFAISS_OPT_LEVEL=$([ "$QNX_ARCH" = x86_64 ] && echo dd || echo generic)"
  "-DBLAS_LIBRARIES=$STAGE$PREFIX/lib/libopenblas.so"
  "-DLAPACK_LIBRARIES=$STAGE$PREFIX/lib/libopenblas.so"
  -DOpenMP_CXX_FLAGS=-fopenmp -DOpenMP_CXX_LIB_NAMES=omp
  "-DOpenMP_omp_LIBRARY=$STAGE$PREFIX/lib/libomp.so"
)
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
