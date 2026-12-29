# python3-jax 0.4.30

> JAX: composable transformations of NumPy programs (grad, jit, vmap), the Python package, with the QNX port from qnx-ports

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/jax-ml/jax/archive/refs/tags/jax-v0.4.30.tar.gz |
| SHA-256 | `55bec6a738d115c0cfd56be3a80a2c3e98cd8618ec4c9b63afa1880ee9f06180` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`python3`](../python3/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_jaxlib`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-jax`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-jax`](https://openqnx.github.io/oss/package/x86_64/python3-jax.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-jax.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-jax` (dependencies come along); one version: `apk add python3-jax=<version>` | `apk del python3-jax` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-jax` (dependencies first) | `oss-get remove python3-jax` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-jaxlib && /usr/local/bin/qnx-port-tests/test_python3_jaxlib    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-jax qnx-test-python3-jaxlib
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-jax.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-jax.list
rm var/lib/manual/python3-jax.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-jax` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (15 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3
```

<details><summary>Full build chain (15)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://github.com/jax-ml/jax/archive/refs/tags/jax-v0.4.30.tar.gz
mkdir -p dist src/python3-jax
curl -fL -o dist/$(basename $URL) $URL
echo "55bec6a738d115c0cfd56be3a80a2c3e98cd8618ec4c9b63afa1880ee9f06180  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-jax --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-jax < ports/python3-jax/patches/0001-qnx-support.patch
```

**[`0001-qnx-support.patch`](patches/0001-qnx-support.patch)** — QNX's own port of JAX 0.4.30 (qnx-ports/aports, extra/jax, its qnx.patch on the upstream jax-v0.4.30 archive; the python3-jax and python3-jaxlib packages oss.qnx.com ships): XLA taken from QNX's fork (github.com/qnx-ports/xla, commit 200f7c98609cc17f97d8837a148a95aea81664b3) instead of openxla/xla, a requirements lock file for Python 3.14 (build/requirements_lock_3_14.txt) and its entry in WORKSPACE, the local repositories @python and @python_qnx in WORKSPACE (the Python toolchain from an installed Python 3.14 instead of a downloaded one), the wheel platform tags nto_x86_64 and nto_aarch64 in jax/tools/build_utils.py, and no __doc__ assignment to the typing.Union objects in jax/_src/basearray.py. Unchanged from QNX's file.

Touches: `after/build/requirements_lock_3_14.txt`, `after/jax/_src/basearray.py`, `after/jax/tools/build_utils.py`, `after/third_party/xla/workspace.bzl`, `after/WORKSPACE` · Upstream status: QNX-specific (from qnx-ports)

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-jax; B=build/$QNX_ARCH/python3-jax; mkdir -p $B
```

```bash
do_build() { JAX_RELEASE=1 qnx_py_wheel_pure; }
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- JAX: composable transformations of NumPy programs -- automatic differentiation (grad), just-in-time compilation to XLA (jit), vectorisation (vmap). This is the pure Python half; the compiled half (XLA and its Python bindings) is the python3-jaxlib port, built from the same source archive. Carries QNX's own port (qnx-ports/aports extra/jax, the python3-jax 0.4.30 package oss.qnx.com ships): its qnx.patch is patches/0001, unchanged; of it, this half uses the change to jax/_src/basearray.py. The wheel is platform independent: the build machine's Python of the target's version makes it (scripts/lib/pywheel.sh). JAX_RELEASE: version 0.4.30 without a date suffix.
- Python modules are imported, not linked: jax's setup.py names jaxlib, ml_dtypes, numpy, opt_einsum and scipy.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-jax`.

### 5. What it installs

474 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-jax` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-jax
ls dists/8.0/*/ | grep '^python3-jax-'
```

This writes `python3-jax-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-jax
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-jax-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-jax-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_jaxlib`](../../tests/src/) links python3-jax the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-jaxlib`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-jaxlib
/usr/local/bin/qnx-port-tests/test_python3_jaxlib
```

```
== python3-jax ==
  ok   ...
PASS python3-jax
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_jaxlib` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_jaxlib`](../../tests/src/) -- a program linked against python3-jax the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - jaxlib version 0.4.30
   - XLA CPU client: platform cpu, … device(s)
   - jax version 0.4.30 on the CPU backend
   - sum of squares 0..9 = 285
   - matrix product
   - 64-bit mode: float64 and int64 arrays
   - jit: sin^2 + cos^2 = 1
   - jit: traced once for two calls of the same shape
   - grad(x^3 + 2x)(2) = 14
   - second derivative = 12
   - vmap(grad): [2, 5, 14]
   - jacfwd of (xy, x+y) at (3, 4)
   - while_loop: 2^10 = 1024
   - scan: running sums 1 3 6 10 15
   - cond
   - solve: A x = b
   - cholesky: L L^T = A
   - eigh: eigenvalues as numpy's
   - svd: singular values as numpy's
   - det = 43
   - random: the same key gives the same numbers
   - random.normal: mean near 0, deviation near 1
   - 0x483df7a0

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-jax 0.4.30-r0 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/python3-jax-0.4.30-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-jax 0.4.30-r0 | ✅ PASS | 2026-12-17 | [log](../../tests/logs/8.0.6/aarch64le/python3-jax-0.4.30-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-jaxlib 0.4.30-r0 | ❌ FAIL | 2026-12-17 | [log](../../tests/logs/8.0.6/aarch64le/python3-jaxlib-0.4.30-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-jaxlib 0.4.30-r1 | ✅ PASS | 2026-12-17 | [log](../../tests/logs/8.0.6/aarch64le/python3-jaxlib-0.4.30-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-jax 0.4.30-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-jax-0.4.30-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-jax 0.4.30-r0 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/x86_64/python3-jax-0.4.30-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-jax 0.4.30-r0 | ✅ PASS | 2026-12-17 | [log](../../tests/logs/8.0.6/x86_64/python3-jax-0.4.30-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-jaxlib 0.4.30-r0 | ❌ FAIL | 2026-12-17 | [log](../../tests/logs/8.0.6/x86_64/python3-jaxlib-0.4.30-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-jaxlib 0.4.30-r1 | ✅ PASS | 2026-12-17 | [log](../../tests/logs/8.0.6/x86_64/python3-jaxlib-0.4.30-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-jax 0.4.30-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-jax-0.4.30-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.4.30**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-jax=<version>`), sources in `ported/python3-jax/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-jax`; port one with `scripts/port-update python3-jax`.

<details><summary>recipe.sh</summary>

```bash
# JAX: composable transformations of NumPy programs -- automatic
# differentiation (grad), just-in-time compilation to XLA (jit),
# vectorisation (vmap). This is the pure Python half; the compiled half (XLA
# and its Python bindings) is the python3-jaxlib port, built from the same
# source archive. Carries QNX's own port (qnx-ports/aports extra/jax, the
# python3-jax 0.4.30 package oss.qnx.com ships): its qnx.patch is
# patches/0001, unchanged; of it, this half uses the change to
# jax/_src/basearray.py.
# The wheel is platform independent: the build machine's Python of the
# target's version makes it (scripts/lib/pywheel.sh). JAX_RELEASE: version
# 0.4.30 without a date suffix.
VERSION=0.4.30
TARBALL=https://github.com/jax-ml/jax/archive/refs/tags/jax-v0.4.30.tar.gz
SHA256=55bec6a738d115c0cfd56be3a80a2c3e98cd8618ec4c9b63afa1880ee9f06180
DEPS="python3"
# Python modules are imported, not linked: jax's setup.py names jaxlib,
# ml_dtypes, numpy, opt_einsum and scipy.
RUNTIME_DEPS="python3 python3-jaxlib numpy python3-scipy python3-ml-dtypes python3-opt-einsum python3-flatbuffers"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_build() { JAX_RELEASE=1 qnx_py_wheel_pure; }
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
