# python3-scikit-learn 1.10.0

> Machine learning in Python: classification, regression, clustering, model selection

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/6a/da/b51443e5b14fa8958d7b48adf27efd7f81b6086a30531ba38b04d03d36ef/scikit_learn-1.10.0.tar.gz |
| SHA-256 | `e69db5781da26e02a7b626538ca35738036431239ca29b45ce7c37a9bdc2c219` |
| Build system | custom (see recipe) |
| QNX patches | 2 |
| Build dependencies | [`numpy`](../numpy/) [`openmp`](../openmp/) |
| Run-time dependencies | [`openmp`](../openmp/) [`python3`](../python3/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_scikit_learn`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-scikit-learn`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-scikit-learn`](https://openqnx.github.io/oss/package/x86_64/python3-scikit-learn.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-scikit-learn.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-scikit-learn` (dependencies come along); one version: `apk add python3-scikit-learn=<version>` | `apk del python3-scikit-learn` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-scikit-learn` (dependencies first) | `oss-get remove python3-scikit-learn` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-scikit-learn && /usr/local/bin/qnx-port-tests/test_python3_scikit_learn    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-scikit-learn qnx-test-python3-scikit-learn
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-scikit-learn.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-scikit-learn.list
rm var/lib/manual/python3-scikit-learn.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-scikit-learn` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (18 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild numpy openmp
```

<details><summary>Full build chain (18)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`numpy`](../numpy/) [`openblas`](../openblas/) [`openmp`](../openmp/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/6a/da/b51443e5b14fa8958d7b48adf27efd7f81b6086a30531ba38b04d03d36ef/scikit_learn-1.10.0.tar.gz
mkdir -p dist src/python3-scikit-learn
curl -fL -o dist/$(basename $URL) $URL
echo "e69db5781da26e02a7b626538ca35738036431239ca29b45ce7c37a9bdc2c219  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-scikit-learn --strip-components=1
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-scikit-learn < ports/python3-scikit-learn/patches/0001-qnx-openmp-libomp.patch
patch -p1 -d src/python3-scikit-learn < ports/python3-scikit-learn/patches/0002-qnx-aarch64-gcc12-vectorizer-ice.patch
```

**[`0001-qnx-openmp-libomp.patch`](patches/0001-qnx-openmp-libomp.patch)** — Use LLVM's libomp for OpenMP on QNX.

> The QNX SDP's GCC has no libgomp. Meson's dependency('OpenMP') probes with
> -fopenmp at link time too, which makes GCC ask for libgomp, so on QNX the
> probe would fail and scikit-learn would be built without OpenMP (its
> estimators then run sequentially). Compile with -fopenmp (GCC emits GOMP_*
> calls) and link against libomp of the openmp port, which implements the
> GOMP_* entry points; its omp.h is found through the 'openmp-include-dir'
> cross-file property. Other systems keep Meson's probe.

Touches: `sklearn/meson.build` · Upstream status: QNX-specific

**[`0002-qnx-aarch64-gcc12-vectorizer-ice.patch`](patches/0002-qnx-aarch64-gcc12-vectorizer-ice.patch)** — GCC 12.2 aarch64 ICE in the vectorizer on _kd_tree/_ball_tree: build them without -ftree-vectorize on QNX aarch64.

> The SDP 8.0 aarch64 compiler (GCC 12.2) stops with "internal compiler error:
> in vect_transform_reduction, at tree-vect-loop.cc:7457" on
> __pyx_f_7sklearn_9neighbors_8_kd_tree_min_rdist32 at -O3 (meson buildtype
> release). x86_64 builds fine. Only these two generated modules lose loop
> vectorization, only on QNX aarch64; the rest of the package keeps -O3.

Touches: `sklearn/neighbors/meson.build` · Upstream status: Inappropriate [compiler bug workaround]

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-scikit-learn; B=build/$QNX_ARCH/python3-scikit-learn; mkdir -p $B
```

```bash
do_configure() {
  local sp="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages"
  qnx_py_venv "meson-python>=0.17.1,<0.23.0" "meson>=1.9.0" "Cython>=3.1.2,<3.2.6" \
              "numpy==$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/numpy/recipe.sh")" \
              "scipy==$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/python3-scipy/recipe.sh")" \
              "patchelf>=0.11.0" || return 1
  [ -d "$sp/numpy/_core/include" ] || { echo "staged numpy headers missing"; return 1; }
  [ -f "$STAGE$PREFIX/include/omp.h" ] && [ -e "$STAGE$PREFIX/lib/libomp.so" ] || { echo "staged libomp missing (openmp port)"; return 1; }
  qnx_py_crossfile "numpy-include-dir = '$sp/numpy/_core/include'" "openmp-include-dir = '$STAGE$PREFIX/include'"
}
```

```bash
do_build() {
  qnx_py_wheel -Cbuild-dir="$B/build" -Csetup-args="--cross-file=$B/qnx-cross.ini" \
    -Csetup-args="--native-file=$B/qnx-native.ini" -Csetup-args="--wrap-mode=nodownload"
}
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- scikit-learn: machine learning in Python -- classification, regression, clustering, dimensionality reduction, model selection and preprocessing on numpy and scipy. Cross built like scipy (meson-python with a cross file, scripts/lib/pywheel.sh): its Cython and C/C++ extensions compile against the target's staged numpy headers (the numpy-include-dir cross property); Cython runs in the build venv, where the build machine's scipy wheel of the scipy port's version provides the .pxd files of scipy.linalg.cython_blas (the BLAS functions are taken from the target's scipy at run time, through its capsules). OpenMP: the SDP's GCC has no libgomp, so the extensions are compiled with -fopenmp (GCC's GOMP_* calls) and linked against libomp of the openmp port, which implements them, as faiss is; patch 0001 makes Meson do that on QNX instead of its OpenMP probe (which would link with -fopenmp and ask for libgomp), with omp.h from the openmp-include-dir cross property. threadpoolctl finds libomp at run time and limits its threads.
- The build requirements of pyproject.toml: meson-python>=0.17.1,<0.23.0, Cython>=3.1.2,<3.2.6 (newer ones excluded until cython/cython#7846 is fixed), numpy<2.6 and scipy<1.19 (here the ports' versions), and Meson 1.9.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-scikit-learn`.

### 5. What it installs

1008 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-scikit-learn` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-scikit-learn
ls dists/8.0/*/ | grep '^python3-scikit-learn-'
```

This writes `python3-scikit-learn-<ver>-r0.tar.gz` (run time) and `python3-scikit-learn-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-scikit-learn
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-scikit-learn-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-scikit-learn-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_scikit_learn`](../../tests/src/) links python3-scikit-learn the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-scikit-learn`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-scikit-learn
/usr/local/bin/qnx-port-tests/test_python3_scikit_learn
```

```
== python3-scikit-learn ==
  ok   ...
PASS python3-scikit-learn
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_scikit_learn` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_scikit_learn`](../../tests/src/) -- a program linked against python3-scikit-learn the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - built with OpenMP
   - OpenMP threads available: … (cpu_count …)
   - threadpoolctl sees the OpenMP runtime: …
   - threadpool_limits(1) reaches OpenMP
   - show_versions dependency table
   - LinearRegression recovers 3, -2 and intercept 5
   - Ridge equals (X'X + aI)^-1 X'y
   - LogisticRegression separates two blobs
   - SVC (libsvm) separates them
   - a decision tree learns XOR in depth 2 with 4 leaves
   - export_text
   - random forest: held-out accuracy …, importance on the two used features
   - HistGradientBoostingRegressor (OpenMP) R^2 …
   - k-means puts each blob of 100 in its own cluster
   - the centers are the blob means
   - 1 and 4 OpenMP threads give the same clustering
   - DBSCAN finds three clusters
   - pairwise_distances_argmin (OpenMP Cython) equals brute force
   - kd-tree k-NN equals brute force
   - ball tree agrees
   - PCA explained variances equal the squared singular values / (n-1)
   - StandardScaler: mean 0, std 1
   - MinMaxScaler
   - OneHotEncoder
   - dog
   - ... and 12 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-scikit-learn 1.10.0-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/python3-scikit-learn-1.10.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-scikit-learn 1.10.0-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/python3-scikit-learn-1.10.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.10.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-scikit-learn=<version>`), sources in `ported/python3-scikit-learn/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-scikit-learn`; port one with `scripts/port-update python3-scikit-learn`.

<details><summary>recipe.sh</summary>

```bash
# scikit-learn: machine learning in Python -- classification, regression,
# clustering, dimensionality reduction, model selection and preprocessing
# on numpy and scipy. Cross built like scipy (meson-python with a cross
# file, scripts/lib/pywheel.sh): its Cython and C/C++ extensions compile
# against the target's staged numpy headers (the numpy-include-dir cross
# property); Cython runs in the build venv, where the build machine's scipy
# wheel of the scipy port's version provides the .pxd files of
# scipy.linalg.cython_blas (the BLAS functions are taken from the target's
# scipy at run time, through its capsules).
# OpenMP: the SDP's GCC has no libgomp, so the extensions are compiled with
# -fopenmp (GCC's GOMP_* calls) and linked against libomp of the openmp
# port, which implements them, as faiss is; patch 0001 makes Meson do that
# on QNX instead of its OpenMP probe (which would link with -fopenmp and
# ask for libgomp), with omp.h from the openmp-include-dir cross property.
# threadpoolctl finds libomp at run time and limits its threads.
VERSION=1.10.0
TARBALL=https://files.pythonhosted.org/packages/6a/da/b51443e5b14fa8958d7b48adf27efd7f81b6086a30531ba38b04d03d36ef/scikit_learn-1.10.0.tar.gz
SHA256=e69db5781da26e02a7b626538ca35738036431239ca29b45ce7c37a9bdc2c219
DEPS="numpy openmp"
RUNTIME_DEPS="numpy python3-scipy python3-joblib python3-narwhals python3-threadpoolctl openmp"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# The build requirements of pyproject.toml: meson-python>=0.17.1,<0.23.0,
# Cython>=3.1.2,<3.2.6 (newer ones excluded until cython/cython#7846 is fixed),
# numpy<2.6 and scipy<1.19 (here the ports' versions), and Meson 1.9.
do_configure() {
  local sp="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages"
  qnx_py_venv "meson-python>=0.17.1,<0.23.0" "meson>=1.9.0" "Cython>=3.1.2,<3.2.6" \
              "numpy==$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/numpy/recipe.sh")" \
              "scipy==$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/python3-scipy/recipe.sh")" \
              "patchelf>=0.11.0" || return 1
  [ -d "$sp/numpy/_core/include" ] || { echo "staged numpy headers missing"; return 1; }
  [ -f "$STAGE$PREFIX/include/omp.h" ] && [ -e "$STAGE$PREFIX/lib/libomp.so" ] || { echo "staged libomp missing (openmp port)"; return 1; }
  qnx_py_crossfile "numpy-include-dir = '$sp/numpy/_core/include'" "openmp-include-dir = '$STAGE$PREFIX/include'"
}
do_build() {
  qnx_py_wheel -Cbuild-dir="$B/build" -Csetup-args="--cross-file=$B/qnx-cross.ini" \
    -Csetup-args="--native-file=$B/qnx-native.ini" -Csetup-args="--wrap-mode=nodownload"
}
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
