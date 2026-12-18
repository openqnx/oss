# python3-argon2-cffi-bindings 26.2.0

> Low-level CFFI bindings for the Argon2 password hash

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/76/3b/f7bd1daac24c7017b6d09d05c56bb3f71aaae76b2ac4234ed2c00e0dd2d2/argon2_cffi_bindings-26.2.0.tar.gz |
| SHA-256 | `f21ab89bb9850f32b9ca038d9961424bb0d3669d579cbbbfed068cffa6fc0643` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-cffi`](../python3-cffi/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_argon2_cffi_bindings`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-argon2-cffi-bindings`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-argon2-cffi-bindings`](https://openqnx.github.io/oss/package/x86_64/python3-argon2-cffi-bindings.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-argon2-cffi-bindings.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-argon2-cffi-bindings` (dependencies come along); one version: `apk add python3-argon2-cffi-bindings=<version>` | `apk del python3-argon2-cffi-bindings` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-argon2-cffi-bindings` (dependencies first) | `oss-get remove python3-argon2-cffi-bindings` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-argon2-cffi-bindings && /usr/local/bin/qnx-port-tests/test_python3_argon2_cffi_bindings    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-argon2-cffi-bindings qnx-test-python3-argon2-cffi-bindings
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-argon2-cffi-bindings.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-argon2-cffi-bindings.list
rm var/lib/manual/python3-argon2-cffi-bindings.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-argon2-cffi-bindings` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild python3 python3-cffi
```

<details><summary>Full build chain (17)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-cffi`](../python3-cffi/) [`python3-cparser`](../python3-cparser/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/76/3b/f7bd1daac24c7017b6d09d05c56bb3f71aaae76b2ac4234ed2c00e0dd2d2/argon2_cffi_bindings-26.2.0.tar.gz
mkdir -p dist src/python3-argon2-cffi-bindings
curl -fL -o dist/$(basename $URL) $URL
echo "f21ab89bb9850f32b9ca038d9961424bb0d3669d579cbbbfed068cffa6fc0643  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-argon2-cffi-bindings --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-argon2-cffi-bindings; B=build/$QNX_ARCH/python3-argon2-cffi-bindings; mkdir -p $B
```

```bash
do_configure() { qnx_py_venv "scikit-build-core>=1.0" "setuptools-scm>=8"; }
```

```bash
do_build() {
  qnx_py_wheel -Cbuild-dir="$B/build" \
    -Ccmake.define.CMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -Ccmake.define.Python_INCLUDE_DIR="$STAGE$PREFIX/include/python$QNX_PYV" \
    -Ccmake.define.CMAKE_BUILD_TYPE=Release
}
```

```bash
do_install() {
  qnx_py_install || return 1
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/_argon2_cffi_bindings/"_ffi*.so >/dev/null
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- argon2-cffi-bindings (module _argon2_cffi_bindings): the C side of argon2-cffi -- the Argon2 reference library (bundled in the source distribution: the optimised SSE2 code on x86_64, the portable code on aarch64le) and its CFFI module, whose C source is checked into the release. Built for the QNX target by scikit-build-core, as ml_dtypes is (scripts/lib/pywheel.sh); the module uses the stable ABI (_ffi.abi3.so) and needs cffi's _cffi_backend at run time.
- setuptools-scm reads the version from the sdist's PKG-INFO.
- CMake is pointed at the QNX toolchain and the target's Python headers.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-argon2-cffi-bindings`.

### 5. What it installs

6 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-argon2-cffi-bindings` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-argon2-cffi-bindings
ls dists/8.0/*/ | grep '^python3-argon2-cffi-bindings-'
```

This writes `python3-argon2-cffi-bindings-<ver>-r0.tar.gz` (run time) and `python3-argon2-cffi-bindings-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-argon2-cffi-bindings
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-argon2-cffi-bindings-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-argon2-cffi-bindings-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_argon2_cffi_bindings`](../../tests/src/) links python3-argon2-cffi-bindings the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-argon2-cffi-bindings`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-argon2-cffi-bindings
/usr/local/bin/qnx-port-tests/test_python3_argon2_cffi_bindings
```

```
== python3-argon2-cffi-bindings ==
  ok   ...
PASS python3-argon2-cffi-bindings
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_argon2_cffi_bindings` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_argon2_cffi_bindings`](../../tests/src/) -- a program linked against python3-argon2-cffi-bindings the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - the CFFI module is a compiled extension: …
   - argon2i t=2 m=64MiB known answer
   - argon2id t=2 m=64MiB known answer
   - RFC 9106 … vector (4 lanes, 4 threads)
   - encoded hash string
   - argon2_verify accepts the password
   - argon2_verify rejects another
   - error code and message for t=0

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-argon2-cffi-bindings 26.2.0-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/python3-argon2-cffi-bindings-26.2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-argon2-cffi-bindings 26.2.0-r0 | ✅ PASS | 2026-12-13 | [log](../../tests/logs/8.0.6/x86_64/python3-argon2-cffi-bindings-26.2.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **26.2.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-argon2-cffi-bindings=<version>`), sources in `ported/python3-argon2-cffi-bindings/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-argon2-cffi-bindings`; port one with `scripts/port-update python3-argon2-cffi-bindings`.

<details><summary>recipe.sh</summary>

```bash
# argon2-cffi-bindings (module _argon2_cffi_bindings): the C side of
# argon2-cffi -- the Argon2 reference library (bundled in the source
# distribution: the optimised SSE2 code on x86_64, the portable code on
# aarch64le) and its CFFI module, whose C source is checked into the
# release. Built for the QNX target by scikit-build-core, as ml_dtypes is
# (scripts/lib/pywheel.sh); the module uses the stable ABI (_ffi.abi3.so)
# and needs cffi's _cffi_backend at run time.
VERSION=26.2.0
TARBALL=https://files.pythonhosted.org/packages/76/3b/f7bd1daac24c7017b6d09d05c56bb3f71aaae76b2ac4234ed2c00e0dd2d2/argon2_cffi_bindings-26.2.0.tar.gz
SHA256=f21ab89bb9850f32b9ca038d9961424bb0d3669d579cbbbfed068cffa6fc0643
DEPS="python3 python3-cffi"
RUNTIME_DEPS="python3 python3-cffi"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# setuptools-scm reads the version from the sdist's PKG-INFO.
do_configure() { qnx_py_venv "scikit-build-core>=1.0" "setuptools-scm>=8"; }
# CMake is pointed at the QNX toolchain and the target's Python headers.
do_build() {
  qnx_py_wheel -Cbuild-dir="$B/build" \
    -Ccmake.define.CMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -Ccmake.define.Python_INCLUDE_DIR="$STAGE$PREFIX/include/python$QNX_PYV" \
    -Ccmake.define.CMAKE_BUILD_TYPE=Release
}
do_install() {
  qnx_py_install || return 1
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/_argon2_cffi_bindings/"_ffi*.so >/dev/null
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
