# enchant 2.8.23

> Generic spell checking library wrapping several spell checker backends

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/AbiWord/enchant/releases/download/v2.8.23/enchant-2.8.23.tar.gz |
| SHA-256 | `aa9a4947d0eba335424ac8ea8710c233dd72de0c4c8bceaec59de2a12389e7fc` |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | [`glib`](../glib/) [`aspell`](../aspell/) |
| Run-time dependencies | [`aspell`](../aspell/) [`gettext`](../gettext/) [`glib`](../glib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_enchant`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `enchant` (programs, shared libraries, run-time data) and `enchant-dev` (headers, pkg-config/CMake files, static libraries; needs `enchant`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`enchant`](https://openqnx.github.io/oss/package/x86_64/enchant.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/enchant.html)) · [`enchant-dev`](https://openqnx.github.io/oss/package/x86_64/enchant-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/enchant-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add enchant` (dependencies come along); one version: `apk add enchant=<version>` | `apk del enchant` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install enchant` (dependencies first) | `oss-get remove enchant` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`enchant-dev` the same way, by its own name (`apk add enchant-dev`, `oss-get install enchant-dev`, by hand with its own file and list `enchant-dev.list`); remove it before `enchant`, which it needs.

```sh
# on the QNX target, as root
apk add enchant enchant-dev
apk add qnx-test-enchant && /usr/local/bin/qnx-port-tests/test_enchant    # its on-target test, from tests-8.0.6-<arch>
apk del enchant enchant-dev qnx-test-enchant
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/enchant.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/enchant.list
rm var/lib/manual/enchant.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild enchant` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (10 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild glib aspell
```

<details><summary>Full build chain (10)</summary>

[`aspell`](../aspell/) [`bzip2`](../bzip2/) [`gettext`](../gettext/) [`glib`](../glib/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`pcre2`](../pcre2/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
URL=https://github.com/AbiWord/enchant/releases/download/v2.8.23/enchant-2.8.23.tar.gz
mkdir -p dist src/enchant
curl -fL -o dist/$(basename $URL) $URL
echo "aa9a4947d0eba335424ac8ea8710c233dd72de0c4c8bceaec59de2a12389e7fc  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/enchant --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/enchant && cd build/$QNX_ARCH/enchant
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/enchant/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --enable-shared \
    --disable-static \
    --enable-relocatable \
    --with-aspell \
    --without-hunspell \
    --without-nuspell \
    --without-voikko \
    --without-hspell \
    --without-applespell
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- The release tarball, not the git tag.  Enchant's git tree carries gnulib and gl-mod/bootstrap as submodules and expects ./bootstrap to run gnulib-tool; the tarball ships a generated configure and the gnulib sources it uses, so no submodule clone (and no gnulib-tool here) is needed.  README hazard 74.
- --enable-relocatable: enchant dlopens its providers from a path it composes from the compiled-in PKGLIBDIR ("/usr/local/lib/enchant-2").  Without relocation that path is absolute, so the library finds no provider at all unless the tree is installed at exactly the configured prefix -- and the on-target test bundle is deliberately relocatable.  gnulib's relocate() then derives the directory from where the library actually is.
- lib/Makefile.am forces config.h in with GCC's long-form "--include config.h". qcc parses its own command line first and rejects the long form outright ("cc: unknown option: '--include'"); -include is the universally accepted spelling and is exactly equivalent.  Applied to Makefile.in too so the tarball builds without re-running automake. Two build-machine fixes, both in lib/Makefile.{am,in} (patched in the .in too so the release tarball builds without re-running automake): 1. AM_CPPFLAGS forces config.h in with GCC's long-form "--include config.h". qcc parses its own command line before handing the rest to gcc and rejects the long form outright ("cc: unknown option: '--include'").  -include is the universally accepted spelling and is exactly equivalent. 2. nodist_doc_DATA runs "groff -mandoc -Thtml" to render the man page.  The html device needs groff's full install, which the build machine need not have, and the output is documentation for the build host -- nothing the target uses.  The man page itself is still installed.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH enchant`.

### 5. What it installs

13 files under `/usr/local`: 3 shared-library entries, 2 programs, 2 headers.

```
/usr/local/lib/libenchant-2.so
/usr/local/lib/libenchant-2.so.2
/usr/local/lib/libenchant-2.so.2.8.23
/usr/local/bin/enchant-2
/usr/local/bin/enchant-lsmod-2
```

The complete list is `stage/<arch>/.manifest/enchant` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa enchant
ls dists/8.0/*/ | grep '^enchant-'
```

This writes `enchant-<ver>-r0.tar.gz` (run time) and `enchant-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add enchant
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/enchant-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/enchant-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_enchant`](../../tests/src/) links enchant the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-enchant`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-enchant
/usr/local/bin/qnx-port-tests/test_enchant
```

```
== enchant ==
  ok   ...
PASS enchant
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_enchant` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_enchant`](../../tests/src/) -- a program linked against enchant the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - enchant_broker_init
   - broker enumerated at least one provider
   - the aspell provider module loaded
   - enchant_broker_dict_exists returned a boolean
   - enchant_broker_request_dict(en_US)
   - \"hello\" spells correctly
   - \"helllo\" does not

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | enchant 2.8.2-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/enchant-2.8.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | enchant 2.8.2-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/enchant-2.8.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | enchant 2.8.21-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/enchant-2.8.21-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | enchant 2.8.21-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/enchant-2.8.21-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | enchant 2.8.21-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/enchant-2.8.21-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | enchant 2.8.22-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/enchant-2.8.22-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | enchant 2.8.22-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/enchant-2.8.22-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | enchant 2.8.23-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/enchant-2.8.23-r0.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | enchant 2.8.2-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/enchant-2.8.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | enchant 2.8.2-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/enchant-2.8.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | enchant 2.8.21-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/enchant-2.8.21-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | enchant 2.8.21-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/enchant-2.8.21-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | enchant 2.8.21-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/enchant-2.8.21-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | enchant 2.8.22-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/enchant-2.8.22-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | enchant 2.8.22-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/enchant-2.8.22-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | enchant 2.8.23-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/enchant-2.8.23-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.8.23**. Kept from earlier: `2.8.2` ([recipe and patches](versions/2.8.2/)), `2.8.21` ([recipe and patches](versions/2.8.21/)), `2.8.22` ([recipe and patches](versions/2.8.22/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add enchant=<version>`), sources in `ported/enchant/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates enchant`; port one with `scripts/port-update enchant`.

<details><summary>recipe.sh</summary>

```bash
VERSION=2.8.23
# The release tarball, not the git tag.  Enchant's git tree carries gnulib and
# gl-mod/bootstrap as submodules and expects ./bootstrap to run gnulib-tool;
# the tarball ships a generated configure and the gnulib sources it uses, so
# no submodule clone (and no gnulib-tool here) is needed.  README hazard 74.
TARBALL=https://github.com/AbiWord/enchant/releases/download/v2.8.23/enchant-2.8.23.tar.gz
SHA256=aa9a4947d0eba335424ac8ea8710c233dd72de0c4c8bceaec59de2a12389e7fc
DEPS="glib aspell"
BUILDSYS=autotools
# --enable-relocatable: enchant dlopens its providers from a path it composes
# from the compiled-in PKGLIBDIR ("/usr/local/lib/enchant-2").  Without
# relocation that path is absolute, so the library finds no provider at all
# unless the tree is installed at exactly the configured prefix -- and the
# on-target test bundle is deliberately relocatable.  gnulib's relocate() then
# derives the directory from where the library actually is.
CONF_ARGS_EXTRA=( --enable-shared --disable-static --enable-relocatable
                  --with-aspell --without-hunspell
                  --without-nuspell --without-voikko --without-hspell --without-applespell )

# lib/Makefile.am forces config.h in with GCC's long-form "--include config.h".
# qcc parses its own command line first and rejects the long form outright
# ("cc: unknown option: '--include'"); -include is the universally accepted
# spelling and is exactly equivalent.  Applied to Makefile.in too so the
# tarball builds without re-running automake.
# Two build-machine fixes, both in lib/Makefile.{am,in} (patched in the .in too
# so the release tarball builds without re-running automake):
#
#  1. AM_CPPFLAGS forces config.h in with GCC's long-form "--include config.h".
#     qcc parses its own command line before handing the rest to gcc and rejects
#     the long form outright ("cc: unknown option: '--include'").  -include is
#     the universally accepted spelling and is exactly equivalent.
#  2. nodist_doc_DATA runs "groff -mandoc -Thtml" to render the man page.  The
#     html device needs groff's full install, which the build machine need not
#     have, and the output is documentation for the build host -- nothing the
#     target uses.  The man page itself is still installed.
do_patch() {
  cd "$SRCROOT" || return 1
  # 1. AM_CPPFLAGS forces config.h in with GCC's long-form "--include config.h".
  #    qcc parses its own command line before handing the rest to gcc and
  #    rejects the long form outright ("cc: unknown option: '--include'").
  #    -include is the universally accepted spelling and is equivalent.
  # 2. nodist_doc_DATA renders the man pages to HTML with "groff -Thtml".  The
  #    html device is not in groff-base, it is documentation for the *build*
  #    machine, and nothing on the target reads it.  The man pages themselves
  #    are still installed.  Patched in Makefile.in as well as Makefile.am so
  #    the release tarball builds without re-running automake.
  sed -i -e 's/--include config\.h/-include config.h/' \
         -e 's/^nodist_doc_DATA = .*/nodist_doc_DATA =/' \
         lib/Makefile.am lib/Makefile.in src/Makefile.am src/Makefile.in
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
