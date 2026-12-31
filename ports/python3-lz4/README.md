# python3-lz4 4.4.5

> LZ4 compression bindings for Python (frame and block formats, on the system lz4)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/57/51/f1b86d93029f418033dddf9b9f79c8d2641e7454080478ee2aab5123173e/lz4-4.4.5.tar.gz |
| SHA-256 | `5f0b9e53c1e82e88c10d7c180069363980136b9d7a8306c4dca4f760d60c39f0` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`lz4`](../lz4/) |
| Run-time dependencies | [`lz4`](../lz4/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_lz4`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-lz4`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-lz4`](https://openqnx.github.io/oss/package/x86_64/python3-lz4.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-lz4.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-lz4` (dependencies come along); one version: `apk add python3-lz4=<version>` | `apk del python3-lz4` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-lz4` (dependencies first) | `oss-get remove python3-lz4` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-lz4 && /usr/local/bin/qnx-port-tests/test_python3_lz4    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-lz4 qnx-test-python3-lz4
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-lz4.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-lz4.list
rm var/lib/manual/python3-lz4.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-lz4` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (16 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 lz4
```

<details><summary>Full build chain (16)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`lz4`](../lz4/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/57/51/f1b86d93029f418033dddf9b9f79c8d2641e7454080478ee2aab5123173e/lz4-4.4.5.tar.gz
mkdir -p dist src/python3-lz4
curl -fL -o dist/$(basename $URL) $URL
echo "5f0b9e53c1e82e88c10d7c180069363980136b9d7a8306c4dca4f760d60c39f0  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-lz4 --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-lz4; B=build/$QNX_ARCH/python3-lz4; mkdir -p $B
```

```bash
do_configure() { qnx_py_venv "setuptools>=77" "setuptools_scm[toml]>=6.2" "pkgconfig"; }
```

```bash
do_build() {
  rm -rf "$S/build"   # setuptools' build tree is in the source: no stale objects
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV -I$STAGE$PREFIX/include $QNX_PREFIX_MAP_FLAGS" \
  LDFLAGS="-L$STAGE$PREFIX/lib" \
  PYLZ4_USE_SYSTEM_LZ4=1 qnx_py_wheel || return 1
  # The bundled sources are only compiled when pkg-config did not find
  # liblz4: their objects would be in the build tree.
  if find "$S/build" -path '*lz4libs*' -name '*.o' | grep -q .; then
    echo "the bundled lz4 was compiled instead of the system library"; return 1
  fi
}
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- python-lz4: LZ4 compression for Python -- lz4.frame (the interoperable frame format: one-shot, streaming, file objects) and lz4.block (the experimental lz4.stream module is not built, as upstream's default). C extension modules, cross compiled like python-zstandard (scripts/lib/pywheel.sh). setup.py asks pkg-config for liblz4 and links the ported lz4 library instead of compiling the copy bundled in the sdist (lz4libs/); the build stops if that did not happen.
- setuptools_scm and pkgconfig: named in pyproject.toml's build requirements (the version comes from the sdist's PKG-INFO).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-lz4`.

### 5. What it installs

12 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-lz4` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-lz4
ls dists/8.0/*/ | grep '^python3-lz4-'
```

This writes `python3-lz4-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-lz4
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-lz4-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-lz4-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_lz4`](../../tests/src/) links python3-lz4 the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-lz4`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-lz4
/usr/local/bin/qnx-port-tests/test_python3_lz4
```

```
== python3-lz4 ==
  ok   ...
PASS python3-lz4
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_lz4` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_lz4`](../../tests/src/) -- a program linked against python3-lz4 the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - package version is 4.4.5
   - liblz4 is 1.7.5 or newer (number …)
   - block: literal-only sequence 50 'hello' -> hello
   - block: overlapping match at offset 2 expands to 'ab' x 6 + 'ccccc'
   - block: offset before the start raises LZ4BlockError
   - little
   - block: round trip, compressed below 5%
   - block: high compression round trip without stored size
   - block: round trip with a dictionary
   - frame: hand-built frame with a stored block -> hello
   - frame: wrong header checksum raises
   - frame: compress() output starts with the magic 04 22 4D 18
   - frame: the header records the content size
   - frame: one-shot round trip
   - frame: linked blocks, both checksums and 64 KB block size are in the header
   - frame: round trip with linked blocks and checksums
   - frame: a flipped byte in a checksummed frame is detected
   - frame: chunked compressor and decompressor round trip (333-byte reads)
   - frame: file written through lz4.frame.open starts with the magic
   - frame: file object reads, seeks and reads the tail
   - frame: decompress() of two concatenated frames returns the first
   - frame: the file object reads through both concatenated frames

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-lz4 4.4.5-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/python3-lz4-4.4.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-lz4 4.4.5-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/python3-lz4-4.4.5-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.4.5**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-lz4=<version>`), sources in `ported/python3-lz4/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-lz4`; port one with `scripts/port-update python3-lz4`.

<details><summary>recipe.sh</summary>

```bash
# python-lz4: LZ4 compression for Python -- lz4.frame (the interoperable
# frame format: one-shot, streaming, file objects) and lz4.block (the
# experimental lz4.stream module is not built, as upstream's default). C
# extension modules, cross compiled like python-zstandard
# (scripts/lib/pywheel.sh). setup.py asks pkg-config for liblz4 and links
# the ported lz4 library instead of compiling the copy bundled in the
# sdist (lz4libs/); the build stops if that did not happen.
VERSION=4.4.5
TARBALL=https://files.pythonhosted.org/packages/57/51/f1b86d93029f418033dddf9b9f79c8d2641e7454080478ee2aab5123173e/lz4-4.4.5.tar.gz
SHA256=5f0b9e53c1e82e88c10d7c180069363980136b9d7a8306c4dca4f760d60c39f0
DEPS="python3 lz4"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# setuptools_scm and pkgconfig: named in pyproject.toml's build
# requirements (the version comes from the sdist's PKG-INFO).
do_configure() { qnx_py_venv "setuptools>=77" "setuptools_scm[toml]>=6.2" "pkgconfig"; }
do_build() {
  rm -rf "$S/build"   # setuptools' build tree is in the source: no stale objects
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV -I$STAGE$PREFIX/include $QNX_PREFIX_MAP_FLAGS" \
  LDFLAGS="-L$STAGE$PREFIX/lib" \
  PYLZ4_USE_SYSTEM_LZ4=1 qnx_py_wheel || return 1
  # The bundled sources are only compiled when pkg-config did not find
  # liblz4: their objects would be in the build tree.
  if find "$S/build" -path '*lz4libs*' -name '*.o' | grep -q .; then
    echo "the bundled lz4 was compiled instead of the system library"; return 1
  fi
}
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
