# python3-fs 2.4.16

> PyFilesystem2: a common interface to memory, OS, archive and other filesystems

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/5d/a9/af5bfd5a92592c16cdae5c04f68187a309be8a146b528eac3c6e30edbad2/fs-2.4.16.tar.gz |
| SHA-256 | `ae97c7d51213f4b70b6a958292530289090de3a7e15841e108fbe144f069d313` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`python3`](../python3/) [`python3-appdirs`](../python3-appdirs/) [`python3-setuptools`](../python3-setuptools/) [`python3-six`](../python3-six/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_pylibs_b`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-fs`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-fs`](https://openqnx.github.io/oss/package/x86_64/python3-fs.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-fs.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-fs` (dependencies come along); one version: `apk add python3-fs=<version>` | `apk del python3-fs` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-fs` (dependencies first) | `oss-get remove python3-fs` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-pylibs-b && /usr/local/bin/qnx-port-tests/test_python3_pylibs_b    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-fs qnx-test-python3-pylibs-b
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-fs.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-fs.list
rm var/lib/manual/python3-fs.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-fs` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild python3 python3-appdirs python3-setuptools python3-six
```

<details><summary>Full build chain (18)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-appdirs`](../python3-appdirs/) [`python3-setuptools`](../python3-setuptools/) [`python3-six`](../python3-six/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/5d/a9/af5bfd5a92592c16cdae5c04f68187a309be8a146b528eac3c6e30edbad2/fs-2.4.16.tar.gz
mkdir -p dist src/python3-fs
curl -fL -o dist/$(basename $URL) $URL
echo "ae97c7d51213f4b70b6a958292530289090de3a7e15841e108fbe144f069d313  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-fs --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-fs < ports/python3-fs/patches/0001-no-pkg-resources.patch
```

**[`0001-no-pkg-resources.patch`](patches/0001-no-pkg-resources.patch)** — fs: namespace packages and opener entry points without pkg_resources

> PyFilesystem2 used pkg_resources in three places: fs/__init__.py and
> fs/opener/__init__.py declare namespace packages with
> pkg_resources.declare_namespace, and fs/opener/registry.py imports it to
> look up the "fs.opener" entry points of extensions. setuptools 82 removed
> pkg_resources (we ship setuptools 84), so "import fs" itself failed with
> "No module named 'pkg_resources'". The namespace declarations become
> pkgutil.extend_path (the standard library's form of the same thing: other
> distributions' fs.* packages on sys.path are still found) and the entry
> point lookups importlib.metadata.entry_points(group="fs.opener"[, name=]),
> whose entry points have the same .name and .load(). fs 2.4.16 (2022) is
> the latest release; upstream issues #577, #589 and #590 are still open.

Touches: `fs/__init__.py`, `fs/opener/__init__.py`, `fs/opener/registry.py` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-fs; B=build/$QNX_ARCH/python3-fs; mkdir -p $B
```

```bash
do_build() { qnx_py_wheel_pure; }
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- PyFilesystem2: one API for files in memory, on disk, in archives (fs.memoryfs, fs.osfs, fs.tarfs, fs.zipfs, ...). Pure Python, built from the source distribution so the patch can be applied (see scripts/lib/pywheel.sh). patches/0001: "import fs" needed pkg_resources (namespace packages, opener entry points), which setuptools 82 removed; pkgutil and importlib.metadata do it now.
- Python modules are imported, not linked: what they need is named here (setuptools: fs's metadata still requires it).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-fs`.

### 5. What it installs

63 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-fs` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-fs
ls dists/8.0/*/ | grep '^python3-fs-'
```

This writes `python3-fs-<ver>-r0.tar.gz` (run time) and `python3-fs-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-fs
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-fs-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-fs-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_pylibs_b`](../../tests/src/) links python3-fs the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-pylibs-b`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-pylibs-b
/usr/local/bin/qnx-port-tests/test_python3_pylibs_b
```

```
== python3-fs ==
  ok   ...
PASS python3-fs
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_pylibs_b` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_pylibs_b`](../../tests/src/) -- a program linked against python3-fs the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - qnx
   - absl.flags rejects a bad integer
   - absl.logging verbosity
   - gast: arguments are gast.Name nodes
   - gast round trip through unparse
   - file1.h
   - b1x
   - cppy
   - /a/data.bin
   - fs: file size from getinfo
   - fs: copy_fs to an OS directory
   - fs: TarFS written and read back
   - osfs
   - fs: open_fs('tar://t.tar.gz')
   - fs: open_fs('osfs://osdir')
   - fs: unknown protocol raises UnsupportedProtocol
   - opt_einsum: optimal path of a matrix chain
   - opt_einsum: optimised FLOP count 400000
   - opt_einsum.contract with numpy arrays: exact result
   - py.path.local reads a file
   - distro answers (no os-release on QNX)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-absl-py 2.5.1-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-absl-py-2.5.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-beniget 0.5.0-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-beniget-0.5.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-bracex 3.2.1-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-bracex-3.2.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-cppy 1.3.1-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-cppy-1.3.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-distro 1.9.0-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-distro-1.9.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-fs 2.4.16-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-fs-2.4.16-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-gast 0.7.0-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-gast-0.7.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-opt-einsum 3.4.0-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-opt-einsum-3.4.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-py 1.11.0-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-py-1.11.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-beniget 0.5.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/python3-beniget-0.5.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-bracex 3.2.1-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/python3-bracex-3.2.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-absl-py 2.5.1-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-absl-py-2.5.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-beniget 0.5.1-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-beniget-0.5.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-bracex 3.2.4-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-bracex-3.2.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-cppy 1.3.1-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-cppy-1.3.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-distro 1.9.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-distro-1.9.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-fs 2.4.16-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-fs-2.4.16-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-gast 0.7.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-gast-0.7.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-opt-einsum 3.4.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-opt-einsum-3.4.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-py 1.11.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-py-1.11.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-absl-py 2.5.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/python3-absl-py-2.5.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-beniget 0.5.1-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-beniget-0.5.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-bracex 3.2.4-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-bracex-3.2.4-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-cppy 1.3.1-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-cppy-1.3.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-distro 1.9.0-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-distro-1.9.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-fs 2.4.16-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-fs-2.4.16-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-gast 0.7.0-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-gast-0.7.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-opt-einsum 3.4.0-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-opt-einsum-3.4.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-py 1.11.0-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-py-1.11.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-bracex 3.3-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/python3-bracex-3.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-fs 2.4.16-r2 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/python3-fs-2.4.16-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-bracex 3.4-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/python3-bracex-3.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-absl-py 2.5.1-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-absl-py-2.5.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-beniget 0.5.0-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-beniget-0.5.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-bracex 3.2.1-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-bracex-3.2.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-cppy 1.3.1-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-cppy-1.3.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-distro 1.9.0-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-distro-1.9.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-fs 2.4.16-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-fs-2.4.16-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-gast 0.7.0-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-gast-0.7.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-opt-einsum 3.4.0-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-opt-einsum-3.4.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-py 1.11.0-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-py-1.11.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-beniget 0.5.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/python3-beniget-0.5.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-bracex 3.2.1-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/python3-bracex-3.2.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-absl-py 2.5.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-absl-py-2.5.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-beniget 0.5.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-beniget-0.5.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-bracex 3.2.4-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-bracex-3.2.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-cppy 1.3.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-cppy-1.3.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-distro 1.9.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-distro-1.9.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-fs 2.4.16-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-fs-2.4.16-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-gast 0.7.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-gast-0.7.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-opt-einsum 3.4.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-opt-einsum-3.4.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-py 1.11.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-py-1.11.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-absl-py 2.5.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-absl-py-2.5.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-beniget 0.5.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-beniget-0.5.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-bracex 3.2.4-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-bracex-3.2.4-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-cppy 1.3.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-cppy-1.3.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-distro 1.9.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-distro-1.9.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-fs 2.4.16-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-fs-2.4.16-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-gast 0.7.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-gast-0.7.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-opt-einsum 3.4.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-opt-einsum-3.4.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-py 1.11.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-py-1.11.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-bracex 3.3-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/python3-bracex-3.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-fs 2.4.16-r2 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/python3-fs-2.4.16-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-bracex 3.4-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/python3-bracex-3.4-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.4.16**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-fs=<version>`), sources in `ported/python3-fs/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-fs`; port one with `scripts/port-update python3-fs`.

<details><summary>recipe.sh</summary>

```bash
# PyFilesystem2: one API for files in memory, on disk, in archives
# (fs.memoryfs, fs.osfs, fs.tarfs, fs.zipfs, ...).
# Pure Python, built from the source distribution so the patch can be applied
# (see scripts/lib/pywheel.sh). patches/0001: "import fs" needed
# pkg_resources (namespace packages, opener entry points), which setuptools
# 82 removed; pkgutil and importlib.metadata do it now.
VERSION=2.4.16
TARBALL=https://files.pythonhosted.org/packages/5d/a9/af5bfd5a92592c16cdae5c04f68187a309be8a146b528eac3c6e30edbad2/fs-2.4.16.tar.gz
SHA256=ae97c7d51213f4b70b6a958292530289090de3a7e15841e108fbe144f069d313
DEPS="python3 python3-appdirs python3-setuptools python3-six"
# Python modules are imported, not linked: what they need is named here
# (setuptools: fs's metadata still requires it).
RUNTIME_DEPS="python3 python3-appdirs python3-setuptools python3-six"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
