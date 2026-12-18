# python3-pyzmq 27.3.0

> Python binding of the ZeroMQ messaging library

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/e2/e1/ea46ab0d707219c098065a37d2add5b53d3b124241aa19429bcd0863e5b4/pyzmq-27.3.0.tar.gz |
| SHA-256 | `bbedb3d1d99babc625f1dd9d7438acefd442b36b75073fd6bc1ef7c0a4b96d56` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`libzmq`](../libzmq/) |
| Run-time dependencies | [`libsodium`](../libsodium/) [`libzmq`](../libzmq/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_pyzmq`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-pyzmq`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-pyzmq`](https://openqnx.github.io/oss/package/x86_64/python3-pyzmq.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-pyzmq.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-pyzmq` (dependencies come along); one version: `apk add python3-pyzmq=<version>` | `apk del python3-pyzmq` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-pyzmq` (dependencies first) | `oss-get remove python3-pyzmq` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-pyzmq && /usr/local/bin/qnx-port-tests/test_python3_pyzmq    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-pyzmq qnx-test-python3-pyzmq
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-pyzmq.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-pyzmq.list
rm var/lib/manual/python3-pyzmq.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-pyzmq` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (17 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 libzmq
```

<details><summary>Full build chain (17)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libsodium`](../libsodium/) [`libunistring`](../libunistring/) [`libzmq`](../libzmq/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/e2/e1/ea46ab0d707219c098065a37d2add5b53d3b124241aa19429bcd0863e5b4/pyzmq-27.3.0.tar.gz
mkdir -p dist src/python3-pyzmq
curl -fL -o dist/$(basename $URL) $URL
echo "bbedb3d1d99babc625f1dd9d7438acefd442b36b75073fd6bc1ef7c0a4b96d56  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-pyzmq --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-pyzmq; B=build/$QNX_ARCH/python3-pyzmq; mkdir -p $B
```

```bash
do_configure() { qnx_py_venv "scikit-build-core>=0.10" "cython>=3.0.0" packaging; }
```

```bash
do_build() {
  qnx_py_wheel -Cbuild-dir="$B/build" \
    -Ccmake.define.CMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -Ccmake.define.Python_INCLUDE_DIR="$STAGE$PREFIX/include/python$QNX_PYV" \
    -Ccmake.define.Python_SOABI=cpython-${QNX_PYV/./} \
    -Ccmake.define.CMAKE_BUILD_TYPE=Release \
    -Ccmake.define.ZMQ_PREFIX=auto \
    -Ccmake.define.PYZMQ_NO_BUNDLE=ON \
    -Ccmake.define.PYZMQ_LIBZMQ_RPATH=OFF
}
```

```bash
do_install() {
  qnx_py_install || return 1
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/zmq/backend/cython/"_zmq*.so >/dev/null
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- pyzmq (module zmq): the Python binding of ZeroMQ -- contexts, every socket type, polling, multipart messages, CURVE security, the asyncio and Tornado integrations, devices and the authenticator. Jupyter's kernels and clients talk over it. Its Cython backend (zmq/backend/cython/_zmq) is compiled for the QNX target by scikit-build-core, as ml_dtypes is (scripts/lib/pywheel.sh); Cython runs on the build machine, in the build venv. It links the ported libzmq (ports/libzmq: CURVE through libsodium) and never builds the copy of libzmq and libsodium pyzmq can bundle.
- CMake is pointed at the QNX toolchain and the target's Python headers (FindPython would otherwise take the build machine's, and name the module with its SOABI). libzmq is found through its CMake package in the staging tree (ZMQ_PREFIX=auto, re-rooted by the toolchain file); PYZMQ_NO_BUNDLE makes a missing libzmq an error instead of a download. No RPATH: pyzmq would otherwise record the staging tree's lib directory in the module, and the target finds libzmq in its own library path.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-pyzmq`.

### 5. What it installs

93 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-pyzmq` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-pyzmq
ls dists/8.0/*/ | grep '^python3-pyzmq-'
```

This writes `python3-pyzmq-<ver>-r0.tar.gz` (run time) and `python3-pyzmq-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-pyzmq
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-pyzmq-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-pyzmq-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_pyzmq`](../../tests/src/) links python3-pyzmq the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-pyzmq`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-pyzmq
/usr/local/bin/qnx-port-tests/test_python3_pyzmq
```

```
== python3-pyzmq ==
  ok   ...
PASS python3-pyzmq
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_pyzmq` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_pyzmq`](../../tests/src/) -- a program linked against python3-pyzmq the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - pyzmq and libzmq 4.x
   - libzmq has CURVE (libsodium)
   - the Cython backend is used: …
   - Z85 encode (RFC 32 test vector)
   - Z85 decode
   - SUB receives only its topic (… messages)
   - a 1 MiB multipart message, zero-copy frames
   - ROUTER sees each DEALER identity
   - replies routed back by identity
   - curve_keypair and curve_public agree
   - CURVE-encrypted request arrives
   - CURVE-encrypted reply
   - asyncio PAIR echo, 5 messages

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyzmq 27.3.0-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/python3-pyzmq-27.3.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyzmq 27.3.0-r0 | ✅ PASS | 2026-12-13 | [log](../../tests/logs/8.0.6/x86_64/python3-pyzmq-27.3.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **27.3.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-pyzmq=<version>`), sources in `ported/python3-pyzmq/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-pyzmq`; port one with `scripts/port-update python3-pyzmq`.

<details><summary>recipe.sh</summary>

```bash
# pyzmq (module zmq): the Python binding of ZeroMQ -- contexts, every socket
# type, polling, multipart messages, CURVE security, the asyncio and Tornado
# integrations, devices and the authenticator. Jupyter's kernels and
# clients talk over it.
# Its Cython backend (zmq/backend/cython/_zmq) is compiled for the QNX
# target by scikit-build-core, as ml_dtypes is (scripts/lib/pywheel.sh);
# Cython runs on the build machine, in the build venv.
# It links the ported libzmq (ports/libzmq: CURVE through libsodium) and
# never builds the copy of libzmq and libsodium pyzmq can bundle.
VERSION=27.3.0
TARBALL=https://files.pythonhosted.org/packages/e2/e1/ea46ab0d707219c098065a37d2add5b53d3b124241aa19429bcd0863e5b4/pyzmq-27.3.0.tar.gz
SHA256=bbedb3d1d99babc625f1dd9d7438acefd442b36b75073fd6bc1ef7c0a4b96d56
DEPS="python3 libzmq"
RUNTIME_DEPS="python3 libzmq"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv "scikit-build-core>=0.10" "cython>=3.0.0" packaging; }
# CMake is pointed at the QNX toolchain and the target's Python headers
# (FindPython would otherwise take the build machine's, and name the module
# with its SOABI). libzmq is found through its CMake package in the staging
# tree (ZMQ_PREFIX=auto, re-rooted by the toolchain file); PYZMQ_NO_BUNDLE
# makes a missing libzmq an error instead of a download. No RPATH: pyzmq
# would otherwise record the staging tree's lib directory in the module,
# and the target finds libzmq in its own library path.
do_build() {
  qnx_py_wheel -Cbuild-dir="$B/build" \
    -Ccmake.define.CMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -Ccmake.define.Python_INCLUDE_DIR="$STAGE$PREFIX/include/python$QNX_PYV" \
    -Ccmake.define.Python_SOABI=cpython-${QNX_PYV/./} \
    -Ccmake.define.CMAKE_BUILD_TYPE=Release \
    -Ccmake.define.ZMQ_PREFIX=auto \
    -Ccmake.define.PYZMQ_NO_BUNDLE=ON \
    -Ccmake.define.PYZMQ_LIBZMQ_RPATH=OFF
}
do_install() {
  qnx_py_install || return 1
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/zmq/backend/cython/"_zmq*.so >/dev/null
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
