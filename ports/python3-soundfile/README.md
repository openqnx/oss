# python3-soundfile 0.14.0

> Read and write sound files as NumPy arrays through libsndfile

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/d2/db/949331952a6fb1c5b12e9de80fd08747966c2039d1a61db4764fbd3981c2/soundfile-0.14.0.tar.gz |
| SHA-256 | `ba1c1a2d618bca5c406647c83b89f07cc8810fa506a50622a6993ba130c1de11` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`python3`](../python3/) [`libsndfile`](../libsndfile/) [`python3-cffi`](../python3-cffi/) [`numpy`](../numpy/) [`python3-typing-extensions`](../python3-typing-extensions/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_soundfile`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-soundfile`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-soundfile`](https://openqnx.github.io/oss/package/x86_64/python3-soundfile.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-soundfile.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-soundfile` (dependencies come along); one version: `apk add python3-soundfile=<version>` | `apk del python3-soundfile` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-soundfile` (dependencies first) | `oss-get remove python3-soundfile` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-soundfile && /usr/local/bin/qnx-port-tests/test_python3_soundfile    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-soundfile qnx-test-python3-soundfile
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-soundfile.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-soundfile.list
rm var/lib/manual/python3-soundfile.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-soundfile` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (25 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 libsndfile python3-cffi numpy python3-typing-extensions
```

<details><summary>Full build chain (25)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`flac`](../flac/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libogg`](../libogg/) [`libsndfile`](../libsndfile/) [`libunistring`](../libunistring/) [`libvorbis`](../libvorbis/) [`ncurses`](../ncurses/) [`numpy`](../numpy/) [`openblas`](../openblas/) [`openssl`](../openssl/) [`opus`](../opus/) [`python3`](../python3/) [`python3-cffi`](../python3-cffi/) [`python3-cparser`](../python3-cparser/) [`python3-typing-extensions`](../python3-typing-extensions/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/d2/db/949331952a6fb1c5b12e9de80fd08747966c2039d1a61db4764fbd3981c2/soundfile-0.14.0.tar.gz
mkdir -p dist src/python3-soundfile
curl -fL -o dist/$(basename $URL) $URL
echo "ba1c1a2d618bca5c406647c83b89f07cc8810fa506a50622a6993ba130c1de11  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-soundfile --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-soundfile < ports/python3-soundfile/patches/0001-qnx-libsndfile-soname.patch
```

**[`0001-qnx-libsndfile-soname.patch`](patches/0001-qnx-libsndfile-soname.patch)** — Open libsndfile by its soname on QNX, where find_library() finds nothing

> ctypes.util.find_library() asks ldconfig, gcc or ld, none of which a QNX
> target has, and soundfile only falls back to an explicit file name on
> Linux, macOS and Windows, so importing it stopped with "sndfile library
> not found using ctypes.util.find_library". The runtime loader finds
> libsndfile.so.1 by its soname.

Touches: `soundfile.py` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-soundfile; B=build/$QNX_ARCH/python3-soundfile; mkdir -p $B
```

```bash
do_configure() { qnx_py_venv cffi "setuptools>=77"; }
```

```bash
do_build() { PYSOUNDFILE_PLATFORM=qnx qnx_py_wheel_pure; }
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- python-soundfile: reads and writes sound files (WAV, FLAC, OGG, AIFF ...) as NumPy arrays through the ported libsndfile. Pure Python: cffi in ABI mode, the _soundfile module generated at build time from soundfile_build.py, built from the source distribution (scripts/lib/pywheel.sh). Patch 0001: the library is opened by its soname when ctypes.util.find_library() finds nothing, which it never does on QNX (no ldconfig, no compiler on the target).
- Python modules are imported, not linked; libsndfile is dlopen()ed.
- setup.py names the wheel after the machine it is built on (a manylinux tag on a Linux build machine, for the wheels that bundle a libsndfile binary). PYSOUNDFILE_PLATFORM is its switch for building for another platform: any value it has no bundled library for gives the platform independent wheel.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-soundfile`.

### 5. What it installs

8 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-soundfile` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-soundfile
ls dists/8.0/*/ | grep '^python3-soundfile-'
```

This writes `python3-soundfile-<ver>-r0.tar.gz` (run time) and `python3-soundfile-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-soundfile
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-soundfile-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-soundfile-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_soundfile`](../../tests/src/) links python3-soundfile the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-soundfile`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-soundfile
/usr/local/bin/qnx-port-tests/test_python3_soundfile
```

```
== python3-soundfile ==
  ok   ...
PASS python3-soundfile
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_soundfile` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_soundfile`](../../tests/src/) -- a program linked against python3-soundfile the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - libsndfile loaded: version …
   - 16-bit stereo WAV: 8000 frames written and read back identical
   - WAV
   - the standard wave module reads the same header and samples
   - a WAV written by the wave module is read by soundfile
   - default read: float64, the integers divided by 32768
   - partial reads: start/frames, a negative start
   - blocks(): seven blocks of 1024 frames and one of 832
   - 32-bit float WAV: samples exact
   - 24-bit WAV holds the 16-bit samples
   - an in-memory file object (virtual I/O callbacks)
   - SoundFile object: two writes, seek, read to the end
   - PCM_16
   - FLAC: lossless, and smaller than the WAV
   - Ogg Vorbis: written and its header read back
   - a missing file raises LibsndfileError (…)
   - a file that is not audio raises LibsndfileError
   - an impossible format/subtype pair is refused

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-soundfile 0.14.0-r0 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/python3-soundfile-0.14.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-soundfile 0.14.0-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/x86_64/python3-soundfile-0.14.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.14.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-soundfile=<version>`), sources in `ported/python3-soundfile/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-soundfile`; port one with `scripts/port-update python3-soundfile`.

<details><summary>recipe.sh</summary>

```bash
# python-soundfile: reads and writes sound files (WAV, FLAC, OGG, AIFF ...)
# as NumPy arrays through the ported libsndfile. Pure Python: cffi in ABI
# mode, the _soundfile module generated at build time from
# soundfile_build.py, built from the source distribution
# (scripts/lib/pywheel.sh). Patch 0001: the library is opened by its soname
# when ctypes.util.find_library() finds nothing, which it never does on QNX
# (no ldconfig, no compiler on the target).
VERSION=0.14.0
TARBALL=https://files.pythonhosted.org/packages/d2/db/949331952a6fb1c5b12e9de80fd08747966c2039d1a61db4764fbd3981c2/soundfile-0.14.0.tar.gz
SHA256=ba1c1a2d618bca5c406647c83b89f07cc8810fa506a50622a6993ba130c1de11
DEPS="python3 libsndfile python3-cffi numpy python3-typing-extensions"
# Python modules are imported, not linked; libsndfile is dlopen()ed.
RUNTIME_DEPS="python3 libsndfile python3-cffi numpy python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv cffi "setuptools>=77"; }
# setup.py names the wheel after the machine it is built on (a manylinux
# tag on a Linux build machine, for the wheels that bundle a libsndfile
# binary). PYSOUNDFILE_PLATFORM is its switch for building for another
# platform: any value it has no bundled library for gives the platform
# independent wheel.
do_build() { PYSOUNDFILE_PLATFORM=qnx qnx_py_wheel_pure; }
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
