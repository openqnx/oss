# mujs 1.3.7

> MuJS: small embeddable JavaScript (ES5) interpreter -- libmujs and the mujs shell

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/ccxvii/mujs.git (tag `1.3.7`) |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`readline`](../readline/) |
| Run-time dependencies | [`readline`](../readline/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_mujs`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `mujs` (programs, shared libraries, run-time data) and `mujs-dev` (headers, pkg-config/CMake files, static libraries; needs `mujs`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`mujs`](https://openqnx.github.io/oss/package/x86_64/mujs.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mujs.html)) · [`mujs-dev`](https://openqnx.github.io/oss/package/x86_64/mujs-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mujs-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add mujs` (dependencies come along); one version: `apk add mujs=<version>` | `apk del mujs` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install mujs` (dependencies first) | `oss-get remove mujs` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`mujs-dev` the same way, by its own name (`apk add mujs-dev`, `oss-get install mujs-dev`, by hand with its own file and list `mujs-dev.list`); remove it before `mujs`, which it needs.

```sh
# on the QNX target, as root
apk add mujs mujs-dev
apk add qnx-test-mujs && /usr/local/bin/qnx-port-tests/test_mujs    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del mujs mujs-dev qnx-test-mujs
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/mujs.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/mujs.list
rm var/lib/manual/mujs.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild mujs` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (2 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild readline
```

<details><summary>Full build chain (2)</summary>

[`ncurses`](../ncurses/) [`readline`](../readline/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 1.3.7 --recurse-submodules --shallow-submodules \
    https://github.com/ccxvii/mujs.git src/mujs
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/mujs < ports/mujs/patches/0001-qnx-setjmp-single-eval.patch
```

**[`0001-qnx-setjmp-single-eval.patch`](patches/0001-qnx-setjmp-single-eval.patch)** — Use _setjmp/_longjmp on QNX: its setjmp macro evaluates the buffer argument twice

> QNX's <setjmp.h> defines setjmp(env) as
> "(__sigjmp_prolog((env), 1), _setjmp(env))": the argument is evaluated
> twice. js_try(J) passes js_savetry(J), so every try pushed two levels of
> the try stack and popped one, and js_throw() jumped to a buffer that was
> never filled: libc's check of the buffer aborted the program.
>
> On QNX js_try, js_trypc and js_throw's longjmp use the POSIX
> _setjmp/_longjmp pair, which takes the buffer once and saves no signal mask.

Touches: `jsi.h`, `jsrun.c`, `mujs.h` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/mujs; B=build/$QNX_ARCH/mujs; mkdir -p $B
```

```bash
do_configure() { :; }
```

```bash
do_build() {
  cd "$B" || return 1
  local CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET"
  local CFLAGS="-std=c99 -O2 -Wall -Wextra -Wno-unused-parameter -D_QNX_SOURCE ${QNX_PREFIX_MAP_FLAGS:-} -I$S"
  $CC $CFLAGS -fPIC -c "$S/one.c" -o libmujs.pic.o || return 1
  $CC -shared -Wl,-soname,libmujs.so.3 -o "libmujs.so.$VERSION" libmujs.pic.o -lm || return 1
  ln -sf "libmujs.so.$VERSION" libmujs.so.3 && ln -sf "libmujs.so.$VERSION" libmujs.so || return 1
  $CC $CFLAGS -c "$S/one.c" -o libmujs.o || return 1
  "$QNX_HOST/usr/bin/nto${QNX_CPU}-ar" rcs libmujs.a libmujs.o || return 1
  $CC $CFLAGS -DHAVE_READLINE -I"$STAGE_SYSROOT$PREFIX/include" -o mujs "$S/main.c" -L. -lmujs \
    -L"$STAGE_SYSROOT$PREFIX/lib" -Wl,-rpath-link,"$STAGE_SYSROOT$PREFIX/lib" -lreadline -lm || return 1
  $CC $CFLAGS -o mujs-pp "$S/pp.c" -L. -lmujs -lm || return 1
}
```

```bash
do_install() {
  install -d "$STAGE$PREFIX/lib/pkgconfig" "$STAGE$PREFIX/bin" "$STAGE$PREFIX/include" || return 1
  install -m755 "$B/libmujs.so.$VERSION" "$STAGE$PREFIX/lib/" || return 1
  cp -a "$B/libmujs.so.3" "$B/libmujs.so" "$STAGE$PREFIX/lib/" || return 1
  install -m644 "$B/libmujs.a" "$STAGE$PREFIX/lib/" || return 1
  install -m755 "$B/mujs" "$B/mujs-pp" "$STAGE$PREFIX/bin/" || return 1
  install -m644 "$S/mujs.h" "$STAGE$PREFIX/include/" || return 1
  cat > "$STAGE$PREFIX/lib/pkgconfig/mujs.pc" <<PC
prefix=$PREFIX
libdir=\${prefix}/lib
includedir=\${prefix}/include

Name: mujs
Description: MuJS embeddable Javascript interpreter
Version: $VERSION
Cflags: -I\${includedir}
Libs: -L\${libdir} -lmujs
Libs.private: -lm
PC
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- MuJS: a small embeddable JavaScript interpreter (ECMAScript 5.1) in portable C -- libmujs, the mujs shell and the mujs-pp pretty-printer. mpv runs its JavaScript user scripts with it.
- readline: line editing and history in the interactive mujs shell.
- Upstream is a plain Makefile that builds inside the source directory with the build machine's "cc" and derives the version from "git describe"; the same commands are run here for the target, in the build directory: one.c (all library sources in one translation unit, as upstream's release targets compile it) -> libmujs.so, libmujs.a, mujs, mujs-pp, mujs.pc. Upstream's shared library has no soname or version; it gets libmujs.so.<major.minor.patch> with the soname libmujs.so.3, the name distributions (Debian libmujs3) ship 1.3.x under, so that a program linked to it records a plain library name. -std=c99 as upstream, with _QNX_SOURCE: strict C99 hides gettimeofday() (jsdate.c) and isatty() (main.c) in QNX's headers otherwise.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH mujs`.

### 5. What it installs

8 files under `/usr/local`: 3 shared-library entries, 2 programs, 1 headers.

```
/usr/local/lib/libmujs.so
/usr/local/lib/libmujs.so.1.3.7
/usr/local/lib/libmujs.so.3
/usr/local/bin/mujs
/usr/local/bin/mujs-pp
```

The complete list is `stage/<arch>/.manifest/mujs` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa mujs
ls dists/8.0/*/ | grep '^mujs-'
```

This writes `mujs-<ver>-r0.tar.gz` (run time) and `mujs-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add mujs
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/mujs-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/mujs-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_mujs`](../../tests/src/) links mujs the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-mujs`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-mujs
/usr/local/bin/qnx-port-tests/test_mujs
```

```
== mujs ==
  ok   ...
PASS mujs
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_mujs` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_mujs`](../../tests/src/) -- a program linked against mujs the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - js_newstate(JS_STRICT)
   - js_dostring returns 1 for a script that does not parse
   - temporary script file

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mujs 1.3.7-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/mujs-1.3.7-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mujs 1.3.7-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/mujs-1.3.7-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mujs 1.3.7-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/mujs-1.3.7-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mujs 1.3.7-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/mujs-1.3.7-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.3.7**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add mujs=<version>`), sources in `ported/mujs/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates mujs`; port one with `scripts/port-update mujs`.

<details><summary>recipe.sh</summary>

```bash
# MuJS: a small embeddable JavaScript interpreter (ECMAScript 5.1) in
# portable C -- libmujs, the mujs shell and the mujs-pp pretty-printer.
# mpv runs its JavaScript user scripts with it.
VERSION=1.3.7; GIT=https://github.com/ccxvii/mujs.git; REF=1.3.7
# readline: line editing and history in the interactive mujs shell.
DEPS="readline"
BUILDSYS=custom
# Upstream is a plain Makefile that builds inside the source directory with
# the build machine's "cc" and derives the version from "git describe"; the
# same commands are run here for the target, in the build directory:
# one.c (all library sources in one translation unit, as upstream's release
# targets compile it) -> libmujs.so, libmujs.a, mujs, mujs-pp, mujs.pc.
# Upstream's shared library has no soname or version; it gets
# libmujs.so.<major.minor.patch> with the soname libmujs.so.3, the name
# distributions (Debian libmujs3) ship 1.3.x under, so that a program
# linked to it records a plain library name.
# -std=c99 as upstream, with _QNX_SOURCE: strict C99 hides gettimeofday()
# (jsdate.c) and isatty() (main.c) in QNX's headers otherwise.
do_configure() { :; }
do_build() {
  cd "$B" || return 1
  local CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET"
  local CFLAGS="-std=c99 -O2 -Wall -Wextra -Wno-unused-parameter -D_QNX_SOURCE ${QNX_PREFIX_MAP_FLAGS:-} -I$S"
  $CC $CFLAGS -fPIC -c "$S/one.c" -o libmujs.pic.o || return 1
  $CC -shared -Wl,-soname,libmujs.so.3 -o "libmujs.so.$VERSION" libmujs.pic.o -lm || return 1
  ln -sf "libmujs.so.$VERSION" libmujs.so.3 && ln -sf "libmujs.so.$VERSION" libmujs.so || return 1
  $CC $CFLAGS -c "$S/one.c" -o libmujs.o || return 1
  "$QNX_HOST/usr/bin/nto${QNX_CPU}-ar" rcs libmujs.a libmujs.o || return 1
  $CC $CFLAGS -DHAVE_READLINE -I"$STAGE_SYSROOT$PREFIX/include" -o mujs "$S/main.c" -L. -lmujs \
    -L"$STAGE_SYSROOT$PREFIX/lib" -Wl,-rpath-link,"$STAGE_SYSROOT$PREFIX/lib" -lreadline -lm || return 1
  $CC $CFLAGS -o mujs-pp "$S/pp.c" -L. -lmujs -lm || return 1
}
do_install() {
  install -d "$STAGE$PREFIX/lib/pkgconfig" "$STAGE$PREFIX/bin" "$STAGE$PREFIX/include" || return 1
  install -m755 "$B/libmujs.so.$VERSION" "$STAGE$PREFIX/lib/" || return 1
  cp -a "$B/libmujs.so.3" "$B/libmujs.so" "$STAGE$PREFIX/lib/" || return 1
  install -m644 "$B/libmujs.a" "$STAGE$PREFIX/lib/" || return 1
  install -m755 "$B/mujs" "$B/mujs-pp" "$STAGE$PREFIX/bin/" || return 1
  install -m644 "$S/mujs.h" "$STAGE$PREFIX/include/" || return 1
  cat > "$STAGE$PREFIX/lib/pkgconfig/mujs.pc" <<PC
prefix=$PREFIX
libdir=\${prefix}/lib
includedir=\${prefix}/include

Name: mujs
Description: MuJS embeddable Javascript interpreter
Version: $VERSION
Cflags: -I\${includedir}
Libs: -L\${libdir} -lmujs
Libs.private: -lm
PC
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
