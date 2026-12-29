# python3-greenlet 3.5.6

> Lightweight in-process coroutines for Python (explicit stack switching)

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/3e/6e/0091f175ccd02b02bc8811bbcbcc6ac2e980be116e3b2f7a736ca322bf84/greenlet-3.5.6.tar.gz |
| SHA-256 | `8e67c43bdfc88d5fee6db0d3e40175b362fc95fb85f0412d233b9b203c53a575` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_greenlet`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `python3-greenlet` (programs, shared libraries, run-time data) and `python3-greenlet-dev` (headers, pkg-config/CMake files, static libraries; needs `python3-greenlet`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-greenlet`](https://openqnx.github.io/oss/package/x86_64/python3-greenlet.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-greenlet.html)) · [`python3-greenlet-dev`](https://openqnx.github.io/oss/package/x86_64/python3-greenlet-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-greenlet-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-greenlet` (dependencies come along); one version: `apk add python3-greenlet=<version>` | `apk del python3-greenlet` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-greenlet` (dependencies first) | `oss-get remove python3-greenlet` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`python3-greenlet-dev` the same way, by its own name (`apk add python3-greenlet-dev`, `oss-get install python3-greenlet-dev`, by hand with its own file and list `python3-greenlet-dev.list`); remove it before `python3-greenlet`, which it needs.

```sh
# on the QNX target, as root
apk add python3-greenlet python3-greenlet-dev
apk add qnx-test-python3-greenlet && /usr/local/bin/qnx-port-tests/test_python3_greenlet    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-greenlet python3-greenlet-dev qnx-test-python3-greenlet
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-greenlet.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-greenlet.list
rm var/lib/manual/python3-greenlet.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-greenlet` performs exactly the same steps (2–5) in one command.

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
URL=https://files.pythonhosted.org/packages/3e/6e/0091f175ccd02b02bc8811bbcbcc6ac2e980be116e3b2f7a736ca322bf84/greenlet-3.5.6.tar.gz
mkdir -p dist src/python3-greenlet
curl -fL -o dist/$(basename $URL) $URL
echo "8e67c43bdfc88d5fee6db0d3e40175b362fc95fb85f0412d233b9b203c53a575  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-greenlet --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-greenlet; B=build/$QNX_ARCH/python3-greenlet; mkdir -p $B
```

```bash
do_configure() { qnx_py_venv "setuptools>=77.0.3"; }
```

```bash
do_build() {
  rm -rf "$S/build"   # setuptools' build tree is in the source: no stale objects
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS" CXXFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS" \
  LDCXXSHARED="q++ -V${QCC_TARGET}_cxx -shared" qnx_py_wheel
}
```

```bash
do_install() { qnx_py_install && qnx_py_install_data; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- greenlet: lightweight coroutines switched explicitly inside one thread (greenlet.greenlet, switch/throw, parent chains, getcurrent, settrace, contextvars per greenlet). Each greenlet has its own slice of the C stack, saved and restored by a few lines of assembly per architecture (src/greenlet/platform: switch_amd64_unix.h and switch_aarch64_gcc.h, selected by compiler and CPU, not by operating system). SQLAlchemy's asyncio extension runs its synchronous core in one (greenlet_spawn); gevent and eventlet are built on it. A setuptools C++ extension (greenlet._greenlet), cross compiled like msgpack (scripts/lib/pywheel.sh). setup.py also builds the two small extensions of greenlet.tests, which upstream's wheels carry with the package's own test suite.
- The wheel's .data/headers (greenlet.h, the C API for other extensions) goes where pip puts it: $PREFIX/include/python3.14/greenlet/.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-greenlet`.

### 5. What it installs

99 files under `/usr/local`, 1 headers.

The complete list is `stage/<arch>/.manifest/python3-greenlet` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-greenlet
ls dists/8.0/*/ | grep '^python3-greenlet-'
```

This writes `python3-greenlet-<ver>-r0.tar.gz` (run time) and `python3-greenlet-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-greenlet
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-greenlet-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-greenlet-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_greenlet`](../../tests/src/) links python3-greenlet the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-greenlet`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-greenlet
/usr/local/bin/qnx-port-tests/test_python3_greenlet
```

```
== python3-greenlet ==
  ok   ...
PASS python3-greenlet
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_greenlet` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_greenlet`](../../tests/src/) -- a program linked against python3-greenlet the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - greenlet._greenlet is a compiled extension
   - the installed distribution has the module's version
   - the main greenlet: no parent, active
   - two greenlets pass a counter back and forth
   - the finished greenlet's return value arrives in the parent; the other is still suspended
   - throw(GreenletExit) ends the suspended one; the exception object is the result
   - switch() passes positional and keyword arguments to run
   - two
   - several arguments arrive as a tuple, keywords as a dict
   - a new greenlet is neither started nor dead
   - inner result
   - an explicit parent
   - a cycle of parents is refused (ValueError)
   - switching to a dead greenlet gives the value straight back
   - a subclass with a run method
   - an exception in a greenlet is raised in its parent
   - thrown
   - throw() without arguments: GreenletExit ends it, finally blocks run
   - GreenletExit raised inside is returned to the parent, not raised
   - throw() into a greenlet that never started raises in the caller and kills it
   - greenlet.error and GreenletExit classes
   - a generator built from a greenlet
   - 400 Python frames deep, suspended at the bottom
   - a second greenlet goes 300 frames deep meanwhile
   - both unwind with their own locals intact (80200 and 45150)
   - ... and 19 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-greenlet 3.5.6-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-greenlet-3.5.6-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-greenlet 3.5.6-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-greenlet-3.5.6-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.5.6**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-greenlet=<version>`), sources in `ported/python3-greenlet/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-greenlet`; port one with `scripts/port-update python3-greenlet`.

<details><summary>recipe.sh</summary>

```bash
# greenlet: lightweight coroutines switched explicitly inside one thread
# (greenlet.greenlet, switch/throw, parent chains, getcurrent, settrace,
# contextvars per greenlet). Each greenlet has its own slice of the C
# stack, saved and restored by a few lines of assembly per architecture
# (src/greenlet/platform: switch_amd64_unix.h and switch_aarch64_gcc.h,
# selected by compiler and CPU, not by operating system). SQLAlchemy's
# asyncio extension runs its synchronous core in one (greenlet_spawn);
# gevent and eventlet are built on it. A setuptools C++ extension
# (greenlet._greenlet), cross compiled like msgpack (scripts/lib/pywheel.sh).
# setup.py also builds the two small extensions of greenlet.tests, which
# upstream's wheels carry with the package's own test suite.
VERSION=3.5.6
TARBALL=https://files.pythonhosted.org/packages/3e/6e/0091f175ccd02b02bc8811bbcbcc6ac2e980be116e3b2f7a736ca322bf84/greenlet-3.5.6.tar.gz
SHA256=8e67c43bdfc88d5fee6db0d3e40175b362fc95fb85f0412d233b9b203c53a575
DEPS="python3"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
# The wheel's .data/headers (greenlet.h, the C API for other extensions) goes
# where pip puts it: $PREFIX/include/python3.14/greenlet/.
source "$WS/scripts/lib/pywheel-data.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv "setuptools>=77.0.3"; }
do_build() {
  rm -rf "$S/build"   # setuptools' build tree is in the source: no stale objects
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS" CXXFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS" \
  LDCXXSHARED="q++ -V${QCC_TARGET}_cxx -shared" qnx_py_wheel
}
do_install() { qnx_py_install && qnx_py_install_data; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
