# mupdf 1.28.7

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/ArtifexSoftware/mupdf.git (tag `1.28.7`) |
| Build system | custom (see recipe) |
| QNX patches | 3 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_mupdf`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `mupdf` (programs, shared libraries, run-time data) and `mupdf-dev` (headers, pkg-config/CMake files, static libraries; needs `mupdf`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`mupdf`](https://openqnx.github.io/oss/package/x86_64/mupdf.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mupdf.html)) · [`mupdf-dev`](https://openqnx.github.io/oss/package/x86_64/mupdf-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mupdf-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add mupdf` (dependencies come along); one version: `apk add mupdf=<version>` | `apk del mupdf` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install mupdf` (dependencies first) | `oss-get remove mupdf` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`mupdf-dev` the same way, by its own name (`apk add mupdf-dev`, `oss-get install mupdf-dev`, by hand with its own file and list `mupdf-dev.list`); remove it before `mupdf`, which it needs.

```sh
# on the QNX target, as root
apk add mupdf mupdf-dev
apk add qnx-test-mupdf && /usr/local/bin/qnx-port-tests/test_mupdf    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del mupdf mupdf-dev qnx-test-mupdf
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/mupdf.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/mupdf.list
rm var/lib/manual/mupdf.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild mupdf` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b 1.28.7 --recurse-submodules --shallow-submodules \
    https://github.com/ArtifexSoftware/mupdf.git src/mupdf
```

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/mupdf < ports/mupdf/patches/0001-pipe-overridable.patch
patch -p1 -d src/mupdf < ports/mupdf/patches/0002-qnx-random-seed.patch
patch -p1 -d src/mupdf < ports/mupdf/patches/0003-qnx-setjmp-single-eval.patch
```

**[`0001-pipe-overridable.patch`](patches/0001-pipe-overridable.patch)** — Make -pipe overridable (PIPE=). QNX qcc passes -pipe on to cc1, which refuses it, so the recipe builds with PIPE= (no -pipe).

Touches: `Makerules` · Upstream status: QNX-specific

**[`0002-qnx-random-seed.patch`](patches/0002-qnx-random-seed.patch)** — QNX has neither getentropy() nor getrandom(), so the random seed is read from /dev/urandom (falling back to mupdf's own time-based seed if that fails).

Touches: `source/fitz/random.c` · Upstream status: QNX-specific

**[`0003-qnx-setjmp-single-eval.patch`](patches/0003-qnx-setjmp-single-eval.patch)** — Use _setjmp/_longjmp on QNX: its sigsetjmp/setjmp macros evaluate the buffer argument twice, so fz_try and mujs' js_try pushed two levels per try.

> QNX's <setjmp.h> defines sigsetjmp(env, msk) as
> "(__sigjmp_prolog((env), (msk)), _setjmp(env))" and setjmp(env) as
> sigsetjmp(env, 1): the buffer argument is evaluated twice. mupdf's fz_try
> passes *fz_push_try(ctx), so every fz_try pushed two levels of the exception
> stack and popped one; after about 128 try blocks every command that renders
> (mutool draw) stopped with "exception stack overflow!" and crashed. mujs'
> js_try(J) passes js_savetry(J) the same way, so mutool run aborted. The
> out-of-line sigsetjmp() in libc is no way out: it is a C function that calls
> _setjmp and returns, so the saved frame is gone when longjmp comes back.
>
> On QNX fz_setjmp/fz_longjmp, js_try/js_trypc and js_throw's longjmp use the
> POSIX _setjmp/_longjmp pair, which takes the buffer once and saves no signal
> mask -- what mupdf asks for with sigsetjmp(BUF, 0) on other Unix systems.

Touches: `include/mupdf/fitz/system.h`, `thirdparty/mujs/jsi.h`, `thirdparty/mujs/jsrun.c`, `thirdparty/mujs/mujs.h` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/mupdf; B=build/$QNX_ARCH/mupdf; mkdir -p $B
```

```bash
do_build() { _mumake -j"$(nproc)"; }
```

```bash
do_install() { _mumake prefix="$PREFIX" DESTDIR="$STAGE" install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- mupdf: PDF, XPS and EPUB library and tools (mutool, muraster). Ported by request; see ports/mupdf/README.md. Static library and command-line tools with mupdf's own bundled third-party code (its default); no X11/OpenGL viewers, no -pipe (patch 0001), OS=QNX so no host-specific branch is taken; HAVE_STDINT_H: the ICC header otherwise wants the BSD u_int8_t types QNX does not declare. PTHREAD_LIBS empty: threads are in libc on QNX, there is no libpthread.
- a function, so the per-architecture variables are read when it runs

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH mupdf`.

### 5. What it installs

115 files under `/usr/local`, 1 programs, 82 headers.

```
/usr/local/bin/mutool
```

The complete list is `stage/<arch>/.manifest/mupdf` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa mupdf
ls dists/8.0/*/ | grep '^mupdf-'
```

This writes `mupdf-<ver>-r0.tar.gz` (run time) and `mupdf-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add mupdf
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/mupdf-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/mupdf-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_mupdf`](../../tests/src/) links mupdf the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-mupdf`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-mupdf
/usr/local/bin/qnx-port-tests/test_mupdf
```

```
== mupdf ==
  ok   ...
PASS mupdf
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_mupdf` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_mupdf`](../../tests/src/) -- a program linked against mupdf the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - create: a PDF is written
   - info: 1 page
   - pages: media box 200x100
   - draw -F txt: text extracted
   - render at 72 dpi: 200x100 PNM
   - render at 144 dpi: 400x200 PNG
   - rendering contains the blue rectangle
   - mutool run: JavaScript reads the document

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mupdf 1.28.7-r0 | ❌ FAIL | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/mupdf-1.28.7-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mupdf 1.28.7-r1 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/mupdf-1.28.7-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mupdf 1.28.7-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/mupdf-1.28.7-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mupdf 1.28.7-r0 | ❌ FAIL | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/mupdf-1.28.7-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mupdf 1.28.7-r1 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/mupdf-1.28.7-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mupdf 1.28.7-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/mupdf-1.28.7-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.28.7**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add mupdf=<version>`), sources in `ported/mupdf/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates mupdf`; port one with `scripts/port-update mupdf`.

<details><summary>recipe.sh</summary>

```bash
# mupdf: PDF, XPS and EPUB library and tools (mutool, muraster). Ported by request; see ports/mupdf/README.md.
# Static library and command-line tools with mupdf's own bundled third-party code (its default);
# no X11/OpenGL viewers, no -pipe (patch 0001), OS=QNX so no host-specific branch is taken;
# HAVE_STDINT_H: the ICC header otherwise wants the BSD u_int8_t types QNX does not declare.
# PTHREAD_LIBS empty: threads are in libc on QNX, there is no libpthread.
VERSION=1.28.7; GIT=https://github.com/ArtifexSoftware/mupdf.git; REF=1.28.7
DEPS=""            # components it needs first (ports/<name>), space separated
BUILDSYS=custom
# a function, so the per-architecture variables are read when it runs
_mumake() { make -C "$S" OS=QNX PIPE= HAVE_X11=no HAVE_GLUT=no HAVE_WAYLAND=no HAVE_LIBCRYPTO=no build=release shared=no verbose=yes OUT="$B/out" XCFLAGS="-DHAVE_STDINT_H" PTHREAD_LIBS= \
  CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" AR="$QNX_HOST/usr/bin/nto${QNX_CPU}-ar" "$@"; }
do_build() { _mumake -j"$(nproc)"; }
do_install() { _mumake prefix="$PREFIX" DESTDIR="$STAGE" install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
