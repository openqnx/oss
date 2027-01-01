# python3-debugpy 1.8.23

> Debug Adapter Protocol implementation for Python

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/b9/df/62636635a1611edd5cbaac9f0c1eeedde0fe0947bd8a118902a6a70ab8e2/debugpy-1.8.23.tar.gz |
| SHA-256 | `d4c40b0cb666e65218873ffaafa355fe03fd7f23f4aba1b2e79f4c5086c99c8c` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_debugpy`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-debugpy`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-debugpy`](https://openqnx.github.io/oss/package/x86_64/python3-debugpy.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-debugpy.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-debugpy` (dependencies come along); one version: `apk add python3-debugpy=<version>` | `apk del python3-debugpy` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-debugpy` (dependencies first) | `oss-get remove python3-debugpy` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-debugpy && /usr/local/bin/qnx-port-tests/test_python3_debugpy    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-debugpy qnx-test-python3-debugpy
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-debugpy.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-debugpy.list
rm var/lib/manual/python3-debugpy.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-debugpy` performs exactly the same steps (2–5) in one command.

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
URL=https://files.pythonhosted.org/packages/b9/df/62636635a1611edd5cbaac9f0c1eeedde0fe0947bd8a118902a6a70ab8e2/debugpy-1.8.23.tar.gz
mkdir -p dist src/python3-debugpy
curl -fL -o dist/$(basename $URL) $URL
echo "d4c40b0cb666e65218873ffaafa355fe03fd7f23f4aba1b2e79f4c5086c99c8c  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-debugpy --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-debugpy; B=build/$QNX_ARCH/python3-debugpy; mkdir -p $B
```

```bash
do_configure() { qnx_py_venv "setuptools>=77"; }
```

```bash
do_build() {
  rm -rf "$S/build"
  CFLAGS="-O2 -DNDEBUG -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS" \
  REQUIRE_CYTHON_BUILD=1 qnx_py_wheel
}
```

```bash
do_install() {
  qnx_py_install || return 1
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/debugpy/_vendored/pydevd/_pydevd_bundle/"pydevd_cython*.so >/dev/null || return 1
  qnx_py_scripts "$B"/wheel/*.whl
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- debugpy: the Debug Adapter Protocol implementation for Python (on the vendored pydevd) -- breakpoints, stepping, variables, evaluation, listen/connect and the debugpy-adapter. ipykernel's debugger (JupyterLab's debugger panel) uses it. Built from the source distribution: the published "none-any" wheel carries pydevd's prebuilt helpers for Windows, macOS and Linux, none of which run here. setup.py compiles pydevd's Cython speed-ups (pydevd_cython and, from Python 3.12, _pydevd_sys_monitoring_cython; their C files are pre-generated in the release) with the build machine's Python set up for the QNX target, as the C extensions of scripts/lib/pywheel.sh are; REQUIRE_CYTHON_BUILD makes a failed compile an error instead of a silent fall-back to the slower pure-Python tracer. The process-attach helper (attach to a running PID) is not built: it exists for Linux, macOS and Windows only. CFLAGS keep the workspace path map (QNX_PREFIX_MAP_FLAGS) and NDEBUG, as a release Python's own flags do: without them the Python headers' asserts leave the build machine's include paths in the extensions. Its console scripts are written as launchers in bin/ (qnx_py_scripts).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-debugpy`.

### 5. What it installs

292 files under `/usr/local`, 2 programs.

```
/usr/local/bin/debugpy
/usr/local/bin/debugpy-adapter
```

The complete list is `stage/<arch>/.manifest/python3-debugpy` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-debugpy
ls dists/8.0/*/ | grep '^python3-debugpy-'
```

This writes `python3-debugpy-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-debugpy
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-debugpy-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-debugpy-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_debugpy`](../../tests/src/) links python3-debugpy the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-debugpy`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-debugpy
/usr/local/bin/qnx-port-tests/test_python3_debugpy
```

```
== python3-debugpy ==
  ok   ...
PASS python3-debugpy
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_debugpy` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_debugpy`](../../tests/src/) -- a program linked against python3-debugpy the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - pydevd's Cython speed-ups are compiled: …
   - initialize: capabilities
   - breakpoint at line 5 verified
   - configurationDone
   - attach
   - stopped at the breakpoint
   - threads lists the stopped thread
   - stack: work() at line 5 called from line 6
   - locals n, total, label: …
   - evaluate in the frame: …
   - continue
   - terminated event when the program ends
   - program finished: rc …, output …

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-debugpy 1.8.22-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/python3-debugpy-1.8.22-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-debugpy 1.8.23-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-debugpy-1.8.23-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-debugpy 1.8.23-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/python3-debugpy-1.8.23-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-debugpy 1.8.22-r0 | ✅ PASS | 2026-12-13 | [log](../../tests/logs/8.0.6/x86_64/python3-debugpy-1.8.22-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-debugpy 1.8.23-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-debugpy-1.8.23-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-debugpy 1.8.23-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/python3-debugpy-1.8.23-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.8.23**. Kept from earlier: `1.8.22` ([recipe and patches](versions/1.8.22/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-debugpy=<version>`), sources in `ported/python3-debugpy/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-debugpy`; port one with `scripts/port-update python3-debugpy`.

<details><summary>recipe.sh</summary>

```bash
# debugpy: the Debug Adapter Protocol implementation for Python (on the
# vendored pydevd) -- breakpoints, stepping, variables, evaluation,
# listen/connect and the debugpy-adapter. ipykernel's debugger (JupyterLab's
# debugger panel) uses it.
# Built from the source distribution: the published "none-any" wheel
# carries pydevd's prebuilt helpers for Windows, macOS and Linux, none of
# which run here. setup.py compiles pydevd's Cython speed-ups
# (pydevd_cython and, from Python 3.12, _pydevd_sys_monitoring_cython; their
# C files are pre-generated in the release) with the build machine's Python
# set up for the QNX target, as the C extensions of scripts/lib/pywheel.sh
# are; REQUIRE_CYTHON_BUILD makes a failed compile an error instead of a
# silent fall-back to the slower pure-Python tracer. The process-attach
# helper (attach to a running PID) is not built: it exists for Linux,
# macOS and Windows only.
# CFLAGS keep the workspace path map (QNX_PREFIX_MAP_FLAGS) and NDEBUG, as
# a release Python's own flags do: without them the Python headers' asserts
# leave the build machine's include paths in the extensions.
# Its console scripts are written as launchers in bin/ (qnx_py_scripts).
VERSION=1.8.23
TARBALL=https://files.pythonhosted.org/packages/b9/df/62636635a1611edd5cbaac9f0c1eeedde0fe0947bd8a118902a6a70ab8e2/debugpy-1.8.23.tar.gz
SHA256=d4c40b0cb666e65218873ffaafa355fe03fd7f23f4aba1b2e79f4c5086c99c8c
DEPS="python3"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv "setuptools>=77"; }
do_build() {
  rm -rf "$S/build"
  CFLAGS="-O2 -DNDEBUG -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS" \
  REQUIRE_CYTHON_BUILD=1 qnx_py_wheel
}
do_install() {
  qnx_py_install || return 1
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/debugpy/_vendored/pydevd/_pydevd_bundle/"pydevd_cython*.so >/dev/null || return 1
  qnx_py_scripts "$B"/wheel/*.whl
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
