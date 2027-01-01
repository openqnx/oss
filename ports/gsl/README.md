# gsl 2.9

> GNU Scientific Library: numerical routines for C

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://ftp.gnu.org/gnu/gsl/gsl-2.9.tar.gz |
| SHA-256 | `9af74cd9f2dde82f36eb9bab12b6c56e408f2f635f56e0b117cb29ba6dd1b31e` |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gsl`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gsl` (programs, shared libraries, run-time data) and `gsl-dev` (headers, pkg-config/CMake files, static libraries; needs `gsl`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gsl`](https://openqnx.github.io/oss/package/x86_64/gsl.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gsl.html)) · [`gsl-dev`](https://openqnx.github.io/oss/package/x86_64/gsl-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gsl-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gsl` (dependencies come along); one version: `apk add gsl=<version>` | `apk del gsl` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gsl` (dependencies first) | `oss-get remove gsl` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gsl-dev` the same way, by its own name (`apk add gsl-dev`, `oss-get install gsl-dev`, by hand with its own file and list `gsl-dev.list`); remove it before `gsl`, which it needs.

```sh
# on the QNX target, as root
apk add gsl gsl-dev
apk add qnx-test-gsl && /usr/local/bin/qnx-port-tests/test_gsl    # its on-target test, from tests-8.0.6-<arch>-g
apk del gsl gsl-dev qnx-test-gsl
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gsl.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gsl.list
rm var/lib/manual/gsl.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gsl` performs exactly the same steps (2–5) in one command.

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
URL=https://ftp.gnu.org/gnu/gsl/gsl-2.9.tar.gz
mkdir -p dist src/gsl
curl -fL -o dist/$(basename $URL) $URL
echo "9af74cd9f2dde82f36eb9bab12b6c56e408f2f635f56e0b117cb29ba6dd1b31e  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/gsl --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/gsl && cd build/$QNX_ARCH/gsl
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
ac_cv_func_printf_longdouble=yes \
$OLDPWD/src/gsl/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --enable-shared \
    --disable-static
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gsl: the GNU Scientific Library -- numerical routines in C: special functions, linear algebra and eigensystems, FFTs, integration, root finding and minimisation, least-squares fitting, interpolation, statistics, random numbers and distributions, ODE solvers. libgsl and its reference BLAS, libgslcblas (link "-lgsl -lgslcblas -lm", or another CBLAS in its place), with gsl-config, gsl.pc and the gsl-histogram and gsl-randist programs. Ported by request (oss.qnx.com has gsl).
- Shared libraries only, as the other libraries here.
- configure runs a program to see whether printf and scanf handle long double ("%Lg"); a cross build cannot run it and assumes "no", which compiles the long double fprintf/fscanf functions (gsl_vector_long_double_fprintf, ...) into stubs that only report an error. QNX's C library handles %Lg: tests/src/test_gsl.c writes a long double vector and reads it back on the target. The other run-time checks keep their cross-build answers, which are right for QNX: IEEE comparisons and denormals work, ldexp/frexp handle subnormals (also checked by the test). The floating-point control interface (gsl_ieee_set_mode, the GSL_IEEE_MODE variable) is "unknown" for QNX, as on every system configure has no entry for: QNX has no feenableexcept(), so the C99 <fenv.h> implementation is not selected either. gsl_ieee_set_mode() reports GSL_EUNSUP; nothing else in the library depends on it.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gsl`.

### 5. What it installs

287 files under `/usr/local`: 4 shared-library entries, 3 programs, 273 headers.

```
/usr/local/lib/libgsl.so
/usr/local/lib/libgsl.so.29
/usr/local/lib/libgslcblas.so
/usr/local/lib/libgslcblas.so.0
/usr/local/bin/gsl-config
/usr/local/bin/gsl-histogram
/usr/local/bin/gsl-randist
```

The complete list is `stage/<arch>/.manifest/gsl` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gsl
ls dists/8.0/*/ | grep '^gsl-'
```

This writes `gsl-<ver>-r0.tar.gz` (run time) and `gsl-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gsl
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gsl-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gsl-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gsl`](../../tests/src/) links gsl the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gsl`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gsl
/usr/local/bin/qnx-port-tests/test_gsl
```

```
== gsl ==
  ok   ...
PASS gsl
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gsl` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gsl`](../../tests/src/) -- a program linked against gsl the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - library version matches the headers
   - J0(5) = -0.177596771314338
   - gamma(5) = 24
   - erf(1) = 0.842700792949715
   - 2^10 = 1024, hypot(3,4) = 5
   - LU solve of a 3x3 system: (2, 3, -1)
   - its determinant: -1
   - symmetric eigenvalues of [[2,1],[1,2]]: 1 and 3
   - x^2 - 3x + 2: roots 1 and 2
   - radix-2 FFT of a unit impulse: a flat spectrum
   - mean 3 and sample variance 2.5 of {1..5}
   - gsl_sort
   - normal CDF: P(1.96) = 0.975002104851780
   - its inverse: Pinv(0.975) = 1.959963984540
   - gsl_rng_uniform in [0,1)
   - cblas_ddot (libgslcblas): 32
   - gsl_blas_dgemm: [[19,22],[43,50]]
   - tmpfile
   - gsl_ldexp rounds subnormal results
   - gsl_frexp of the smallest subnormal: 0.5 * 2^-1073

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gsl 2.9-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/aarch64le/gsl-2.9-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gsl 2.9-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/gsl-2.9-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gsl 2.9-r2 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/gsl-2.9-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gsl 2.9-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/gsl-2.9-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gsl 2.9-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/x86_64/gsl-2.9-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gsl 2.9-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/gsl-2.9-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gsl 2.9-r2 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/gsl-2.9-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gsl 2.9-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/gsl-2.9-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.9**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gsl=<version>`), sources in `ported/gsl/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gsl`; port one with `scripts/port-update gsl`.

<details><summary>recipe.sh</summary>

```bash
# gsl: the GNU Scientific Library -- numerical routines in C: special
# functions, linear algebra and eigensystems, FFTs, integration, root finding
# and minimisation, least-squares fitting, interpolation, statistics, random
# numbers and distributions, ODE solvers. libgsl and its reference BLAS,
# libgslcblas (link "-lgsl -lgslcblas -lm", or another CBLAS in its place),
# with gsl-config, gsl.pc and the gsl-histogram and gsl-randist programs.
# Ported by request (oss.qnx.com has gsl).
VERSION=2.9
TARBALL=https://ftp.gnu.org/gnu/gsl/gsl-2.9.tar.gz
SHA256=9af74cd9f2dde82f36eb9bab12b6c56e408f2f635f56e0b117cb29ba6dd1b31e
DEPS=""
BUILDSYS=autotools
# Shared libraries only, as the other libraries here.
CONF_ARGS_EXTRA=( --enable-shared --disable-static )
# configure runs a program to see whether printf and scanf handle long double
# ("%Lg"); a cross build cannot run it and assumes "no", which compiles the
# long double fprintf/fscanf functions (gsl_vector_long_double_fprintf, ...)
# into stubs that only report an error. QNX's C library handles %Lg:
# tests/src/test_gsl.c writes a long double vector and reads it back on the
# target. The other run-time checks keep their cross-build answers, which are
# right for QNX: IEEE comparisons and denormals work, ldexp/frexp handle
# subnormals (also checked by the test).
# The floating-point control interface (gsl_ieee_set_mode, the GSL_IEEE_MODE
# variable) is "unknown" for QNX, as on every system configure has no entry
# for: QNX has no feenableexcept(), so the C99 <fenv.h> implementation is not
# selected either. gsl_ieee_set_mode() reports GSL_EUNSUP; nothing else in the
# library depends on it.
CONF_ENV=( ac_cv_func_printf_longdouble=yes )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
