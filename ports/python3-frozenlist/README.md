# python3-frozenlist 1.8.0

> List for Python that can be frozen (made immutable) after it is filled

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/2d/f5/c831fac6cc817d26fd54c7eaccd04ef7e0288806943f7cc5bbf69f3ac1f0/frozenlist-1.8.0.tar.gz |
| SHA-256 | `3ede829ed8d842f6cd48fc7081d7a41001a56f1f38603f9d49bf3020d59a31ad` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`python3`](../python3/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_frozenlist`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-frozenlist`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-frozenlist`](https://openqnx.github.io/oss/package/x86_64/python3-frozenlist.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-frozenlist.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-frozenlist` (dependencies come along); one version: `apk add python3-frozenlist=<version>` | `apk del python3-frozenlist` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-frozenlist` (dependencies first) | `oss-get remove python3-frozenlist` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-frozenlist && /usr/local/bin/qnx-port-tests/test_python3_frozenlist    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-frozenlist qnx-test-python3-frozenlist
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-frozenlist.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-frozenlist.list
rm var/lib/manual/python3-frozenlist.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-frozenlist` performs exactly the same steps (2–5) in one command.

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
URL=https://files.pythonhosted.org/packages/2d/f5/c831fac6cc817d26fd54c7eaccd04ef7e0288806943f7cc5bbf69f3ac1f0/frozenlist-1.8.0.tar.gz
mkdir -p dist src/python3-frozenlist
curl -fL -o dist/$(basename $URL) $URL
echo "3ede829ed8d842f6cd48fc7081d7a41001a56f1f38603f9d49bf3020d59a31ad  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-frozenlist --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-frozenlist < ports/python3-frozenlist/patches/0001-pep517-backend-build-inplace-setting.patch
```

**[`0001-pep517-backend-build-inplace-setting.patch`](patches/0001-pep517-backend-build-inplace-setting.patch)** — Let the build backend compile the extension in place when asked

> The in-tree PEP 517 backend copies the source into a temporary directory
> with a random name and compiles the Cython extension there. The generated
> C++ file records its own path (__FILE__, for tracebacks), so that random
> name ends up in _frozenlist.so and no two builds give the same file.
> The same backend in yarl and propcache has a "build-inplace" config
> setting (and <NAME>_BUILD_INPLACE) that skips the temporary copy; this
> adds it here. The recipe then builds in a copy of the source at a fixed
> place in the build tree. The default (temporary directory) is unchanged.

Touches: `packaging/pep517_backend/_backend.py` · Upstream status: Backport [the same backend in aio-libs/yarl and aio-libs/propcache]

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-frozenlist; B=build/$QNX_ARCH/python3-frozenlist; mkdir -p $B
```

```bash
do_configure() { qnx_py_venv "setuptools>=77" "expandvars" "Cython>=3.1.1"; }
```

```bash
do_build() {
  rm -rf "$B/src" && cp -a "$S" "$B/src" || return 1
  S="$B/src" CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS" CXXFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS" \
  LDCXXSHARED="q++ -V${QCC_TARGET}_cxx -shared" qnx_py_wheel -Cbuild-inplace=true
}
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- frozenlist: FrozenList, a list that can be frozen (made immutable and hashable) once it is filled; aiohttp and aiosignal keep their handler lists in it. Built with its extension (frozenlist._frozenlist, Cython, compiled as C++ for std::atomic); the pure-Python class stays in the package (FROZENLIST_NO_EXTENSIONS=1 selects it at run time). The package's own PEP 517 backend (packaging/pep517_backend) runs Cython on the build machine (the venv's) and compiles the result with the compiler of the environment, so the extension is cross compiled like the setuptools ones (scripts/lib/pywheel.sh). By default it does that in a copy of the source in a temporary directory with a random name, which the generated file records (__FILE__): with its "build-inplace" setting it compiles where it is, here a copy of the source at a fixed place in the build tree (the source tree is shared by both architectures). Patch 0001 gives this release's backend that setting.
- expandvars: imported by the backend; Cython: what it asks for when it builds the extension (get_requires_for_build_wheel).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-frozenlist`.

### 5. What it installs

10 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-frozenlist` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-frozenlist
ls dists/8.0/*/ | grep '^python3-frozenlist-'
```

This writes `python3-frozenlist-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-frozenlist
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-frozenlist-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-frozenlist-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_frozenlist`](../../tests/src/) links python3-frozenlist the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-frozenlist`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-frozenlist
/usr/local/bin/qnx-port-tests/test_python3_frozenlist
```

```
== python3-frozenlist ==
  ok   ...
PASS python3-frozenlist
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_frozenlist` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_frozenlist`](../../tests/src/) -- a program linked against python3-frozenlist the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - frozenlist._frozenlist is a compiled extension
   - FrozenList is the extension's class
   - the installed distribution has the module's version
   - FrozenList is a MutableSequence
   - FrozenList[int] is a generic alias
   - frozen by eight threads: seen by all, the list is then read-only
   - eight threads read the frozen list
   - 2000 random operations: extension == pure-Python class (… items left)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-frozenlist 1.8.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-frozenlist-1.8.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-frozenlist 1.8.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-frozenlist-1.8.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.8.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-frozenlist=<version>`), sources in `ported/python3-frozenlist/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-frozenlist`; port one with `scripts/port-update python3-frozenlist`.

<details><summary>recipe.sh</summary>

```bash
# frozenlist: FrozenList, a list that can be frozen (made immutable and
# hashable) once it is filled; aiohttp and aiosignal keep their handler
# lists in it. Built with its extension (frozenlist._frozenlist, Cython,
# compiled as C++ for std::atomic); the pure-Python class stays in the
# package (FROZENLIST_NO_EXTENSIONS=1 selects it at run time).
# The package's own PEP 517 backend (packaging/pep517_backend) runs Cython
# on the build machine (the venv's) and compiles the result with the
# compiler of the environment, so the extension is cross compiled like the
# setuptools ones (scripts/lib/pywheel.sh). By default it does that in a
# copy of the source in a temporary directory with a random name, which the
# generated file records (__FILE__): with its "build-inplace" setting it
# compiles where it is, here a copy of the source at a fixed place in the
# build tree (the source tree is shared by both architectures).
# Patch 0001 gives this release's backend that setting.
VERSION=1.8.0
TARBALL=https://files.pythonhosted.org/packages/2d/f5/c831fac6cc817d26fd54c7eaccd04ef7e0288806943f7cc5bbf69f3ac1f0/frozenlist-1.8.0.tar.gz
SHA256=3ede829ed8d842f6cd48fc7081d7a41001a56f1f38603f9d49bf3020d59a31ad
DEPS="python3"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# expandvars: imported by the backend; Cython: what it asks for when it
# builds the extension (get_requires_for_build_wheel).
do_configure() { qnx_py_venv "setuptools>=77" "expandvars" "Cython>=3.1.1"; }
do_build() {
  rm -rf "$B/src" && cp -a "$S" "$B/src" || return 1
  S="$B/src" CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS" CXXFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS" \
  LDCXXSHARED="q++ -V${QCC_TARGET}_cxx -shared" qnx_py_wheel -Cbuild-inplace=true
}
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
