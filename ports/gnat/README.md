# gnat 14.3.0

> GNAT, the GCC Ada compiler, running on QNX

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://ftp.gnu.org/gnu/gcc/gcc-14.3.0/gcc-14.3.0.tar.xz |
| SHA-256 | `e0dc77297625631ac8e50fa92fffefe899a4eb702592da5c32ef04e2293aca3a` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`gnat-runtime`](../gnat-runtime/) [`gprbuild`](../gprbuild/) [`gmp`](../gmp/) [`mpfr`](../mpfr/) [`mpc`](../mpc/) [`libiconv`](../libiconv/) [`zlib`](../zlib/) [`zstd`](../zstd/) |
| Run-time dependencies | [`gmp`](../gmp/) [`libiconv`](../libiconv/) [`mpc`](../mpc/) [`mpfr`](../mpfr/) [`zlib`](../zlib/) [`zstd`](../zstd/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gnat`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gnat` (programs, shared libraries, run-time data) and `gnat-dev` (headers, pkg-config/CMake files, static libraries; needs `gnat`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gnat`](https://openqnx.github.io/oss/package/x86_64/gnat.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gnat.html)) · [`gnat-dev`](https://openqnx.github.io/oss/package/x86_64/gnat-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gnat-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gnat` (dependencies come along); one version: `apk add gnat=<version>` | `apk del gnat` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gnat` (dependencies first) | `oss-get remove gnat` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gnat-dev` the same way, by its own name (`apk add gnat-dev`, `oss-get install gnat-dev`, by hand with its own file and list `gnat-dev.list`); remove it before `gnat`, which it needs.

```sh
# on the QNX target, as root
apk add gnat gnat-dev
apk add qnx-test-gnat && /usr/local/bin/qnx-port-tests/test_gnat    # its on-target test, from tests-8.0.6-<arch>-g
apk del gnat gnat-dev qnx-test-gnat
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gnat.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gnat.list
rm var/lib/manual/gnat.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gnat` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (8 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild gnat-runtime gprbuild gmp mpfr mpc libiconv zlib zstd
```

### 2. Get the upstream source

```bash
URL=https://ftp.gnu.org/gnu/gcc/gcc-14.3.0/gcc-14.3.0.tar.xz
mkdir -p dist src/gnat
curl -fL -o dist/$(basename $URL) $URL
echo "e0dc77297625631ac8e50fa92fffefe899a4eb702592da5c32ef04e2293aca3a  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/gnat --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/gnat; B=build/$QNX_ARCH/gnat; mkdir -p $B
```

```bash
do_patch() {
  local p f
  # the target support of the cross compiler
  for p in "$WS"/ports/gnat-cross/patches/*.patch; do
    patch -d "$SRCROOT" -p1 -s < "$p" || { echo "!! $(basename "$p")"; return 1; }; done
  # The cross compiler reads an SDP tree (<sysroot>/<arch>/lib and .../usr/lib); on the target
  # everything is in <sysroot>/usr/lib (scripts/target-sysroot).
  for f in aarch64/aarch64-nto.h i386/x86_64-nto.h; do
    sed -i -E -e 's,"/(aarch64le|x86_64)/lib/","/lib/",; s,"/(aarch64le|x86_64)/usr/lib/","/usr/lib/",' \
      -e 's,-rpath-link %R/(aarch64le|x86_64)/lib:%R/(aarch64le|x86_64)/usr/lib,-rpath-link %R/usr/lib:'"$PREFIX/lib"',' \
      "$SRCROOT/gcc/config/$f" || return 1
    ! grep -nE '"[^"]*(aarch64le|x86_64)/(usr/)?lib' "$SRCROOT/gcc/config/$f" || { echo "!! $f: SDP paths left"; return 1; }
  done
  # sys/platform.h of QNX defines __SIZE_T and others, which GCC's own stddef.h takes for "size_t
  # is there already" and then declares none. Use QNX's stddef.h, as the SDP's own GCC does.
  f="$SRCROOT/gcc/ginclude/stddef.h"
  { printf '#ifdef __QNX__\n#include_next <stddef.h>\n#else\n'; cat "$f"; printf '#endif /* !__QNX__ */\n'; } > "$f.new" \
    && mv "$f.new" "$f" || return 1
  # the driver's -mcpu=native code is wanted on every aarch64 host, but listed by system
  sed -i 's/^  aarch64\*-\*-freebsd\* | aarch64/  aarch64*-*-nto* | &/; s/^  aarch64\*-\*-nto\* |   /  aarch64*-*-nto* | /' "$SRCROOT/gcc/config.host"
  grep -q '^  aarch64\*-\*-nto\* | aarch64\*-\*-freebsd' "$SRCROOT/gcc/config.host" || return 1
  # QNX's dl_iterate_phdr passes a pointer to const, and GCC 14 refuses the other callback type
  sed -i 's/^phdr_callback (struct dl_phdr_info \*info,/phdr_callback (const struct dl_phdr_info *info,/' "$SRCROOT/libbacktrace/elf.c"
  grep -q '^phdr_callback (const struct' "$SRCROOT/libbacktrace/elf.c" || return 1
}
```

```bash
do_configure() {
  rm -rf "$B"; mkdir -p "$B/hostbin" "$B/obj" && _env && cd "$B/obj" || return 1
  _flags
  # -include stddef.h: gmp.h asks only for size_t, which the stddef.h of the cross compiler does
  # not declare after a QNX header (see do_patch)
  local D="$STAGE_SYSROOT$PREFIX"
  env -u CPPFLAGS -u LDFLAGS \
    CC="$QNX_TRIPLE-gcc -D_QNX_SOURCE -include stddef.h" CXX="$B/hostbin/qnx-c++" CC_FOR_BUILD=gcc CXX_FOR_BUILD=g++ \
    CFLAGS="-O2 $_M" CXXFLAGS="-O2 $_M" ADAFLAGS="$_M" LDFLAGS="$_L" \
    "$S/configure" --build="$("$S/config.guess")" --host="$QNX_TRIPLE" --target="$QNX_TRIPLE" \
      --prefix="$_GP" --with-sysroot="$PREFIX/qnx-sysroot" --with-build-sysroot="$QNX_TARGET" \
      --enable-languages=c,ada --enable-shared --enable-threads=posix --disable-multilib --disable-nls \
      --disable-bootstrap --enable-default-pie --enable-default-ssp --with-gnu-as --with-gnu-ld \
      --disable-lto --disable-plugin --disable-libcc1 --disable-libssp --disable-libquadmath --disable-libgomp \
      --disable-libatomic --disable-libsanitizer --disable-libitm --disable-libvtv --disable-libstdcxx \
      --enable-checking=release --with-gmp="$D" --with-mpfr="$D" --with-mpc="$D" --with-system-zlib --with-zstd="$D" \
      --disable-rpath --with-stage1-ldflags= --with-boot-ldflags= --without-isl \
      --with-pkgversion="openqnx-oss GNAT for QNX 8.0"
}
```

```bash
do_build() {
  _env && _flags && cd "$B/obj" || return 1
  export gcc_cv_libc_provides_ssp=yes
  # selftests would run the target's compiler here
  make -k -j"$(nproc)" SELFTEST_TARGETS= all-gcc && make configure-gnattools \
    && make -C gnattools CC="$QNX_TRIPLE-gcc -D_QNX_SOURCE" CXX="$B/hostbin/qnx-c++" CFLAGS="-O2 $_M" \
         ADAFLAGS="-gnatpg -gnata $_M" LDFLAGS="$_L" gnattools-cross
}
```

```bash
do_install() {
  _env && cd "$B/obj" || return 1
  local X="$ADA_CROSS/lib/gcc/$QNX_TRIPLE/$VERSION" D="$STAGE$_GP" L t f
  L="$D/lib/gcc/$QNX_TRIPLE/$VERSION"
  # (the Ada library itself is not built here: ignore its missing install)
  make SELFTEST_TARGETS= DESTDIR="$STAGE" install-gcc || return 1
  for t in gnat gnatmake gnatbind gnatlink gnatls gnatprep gnatchop gnatclean gnatkr gnatname; do
    [ -x "$D/bin/$t" ] || install -m755 "gcc/$t" "$D/bin/$t" || return 1; done
  # the run-time of the cross compiler: same source, same target
  mkdir -p "$L" && cp -a "$X/adalib" "$X/adainclude" "$X"/crt*.o "$X"/libgcc*.a "$X/ada_target_properties" "$L/" || return 1
  # limits.h: this build does not see the system's and installs one that stops there; the cross
  # compiler's goes on to QNX's limits.h (PATH_MAX and others)
  cp "$X/include/limits.h" "$X/include/syslimits.h" "$L/include/" || return 1
  # the shared run-time is the gnat-runtime component's
  for f in "$L"/adalib/lib*.so; do
    t=$(basename "$f"); case $t in libgnat-*|libgnarl-*) ln -sfn "$PREFIX/lib/$t" "$f";; esac; done
  # assembler and linker: binutils
  mkdir -p "$D/$QNX_TRIPLE/bin"
  for t in as ld ld.bfd ar nm ranlib objdump objcopy strip readelf; do
    ln -sfn "$PREFIX/bin/$t" "$D/$QNX_TRIPLE/bin/$t"; done
  rm -rf "$D/share/info" "$D/share/man/man7" "$D/lib/gcc/$QNX_TRIPLE/$VERSION/install-tools" "$D/libexec/gcc/$QNX_TRIPLE/$VERSION/install-tools"
  ada_check_installed || return 1
  # no debug sections, as every other package
  find "$D/bin" "$D/libexec" -type f -perm -u+x | while read -r f; do "$QNX_TRIPLE-strip" "$f" 2>/dev/null || true; done
  install -Dm644 -t "$STAGE$PREFIX/share/doc/gnat" "$S/COPYING3" "$S/COPYING.RUNTIME"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gnat: GNAT, the GCC Ada compiler, 14.3.0, running on QNX itself: gcc (C and Ada), gnatmake, gnatbind, gnatlink, gnatls, gnatprep, gnatchop, ... and the static Ada run-time. The compiler is the one of ports/gnat-cross (same source, same patches), built to run on the target. It lives in its own directory, so that its "gcc" never hides another compiler: export PATH=/usr/local/gnat/bin:$PATH        # then: gnatmake hello.adb, or gprbuild Assembler and linker are the binutils component's. As with the ported clang, QNX's own headers, C start files and link libraries are not in the package (they are under the SDP license): scripts/target-sysroot copies them from your SDP to /usr/local/qnx-sysroot. License: GPL-3.0-or-later; the run-time (libgnat, libgnarl, libgcc) has the GCC Runtime Library Exception 3.1, so programs compiled with it keep their own license.
- as and ld are run, not linked. A program links with the Ada run-time: the static one (the default) and libgcc.a are in this component's -dev package, as every *.a; the shared one (gnatbind -shared) is the gnat-runtime component's, which adalib/libgnat.so points to. Without them gnatmake and gprbuild stop at "cannot find -lgnat".
- Three compilers: GNAT 14 of this machine for the generators (gen_il, xsnamest); the GNAT cross compiler for the Ada and C parts; the SDP's C++ compiler for the C++ parts (the GNAT cross toolchain has none).
- !/bin/bash
- the flags of configure, once more for the Ada tools

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gnat`.

### 5. What it installs

2526 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/gnat` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gnat
ls dists/8.0/*/ | grep '^gnat-'
```

This writes `gnat-<ver>-r0.tar.gz` (run time) and `gnat-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gnat
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gnat-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gnat-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gnat`](../../tests/src/) links gnat the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gnat`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gnat
/usr/local/bin/qnx-port-tests/test_gnat
```

```
== gnat ==
  ok   ...
PASS gnat
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gnat` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gnat`](../../tests/src/) -- a program linked against gnat the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - … is 14.3
   - gnatprep: the branch and the symbol
   - gnatchop: three units
   - gcc compiles C
   - …: known answers
   - the static one does not need libgnat-14.so
   - the shared one needs libgnat-14.so
   - a type error is refused at line 4

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnat 14.3.0-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/gnat-14.3.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnat 14.3.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/gnat-14.3.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnat 14.3.0-r2 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/gnat-14.3.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnat 14.3.0-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/gnat-14.3.0-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnat 14.3.0-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/gnat-14.3.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnat 14.3.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/gnat-14.3.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnat 14.3.0-r2 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/gnat-14.3.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnat 14.3.0-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/gnat-14.3.0-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **14.3.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gnat=<version>`), sources in `ported/gnat/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gnat`; port one with `scripts/port-update gnat`.

<details><summary>recipe.sh</summary>

```bash
# gnat: GNAT, the GCC Ada compiler, 14.3.0, running on QNX itself: gcc (C and Ada), gnatmake,
# gnatbind, gnatlink, gnatls, gnatprep, gnatchop, ... and the static Ada run-time. The compiler
# is the one of ports/gnat-cross (same source, same patches), built to run on the target.
#
# It lives in its own directory, so that its "gcc" never hides another compiler:
#   export PATH=/usr/local/gnat/bin:$PATH        # then: gnatmake hello.adb, or gprbuild
# Assembler and linker are the binutils component's. As with the ported clang, QNX's own
# headers, C start files and link libraries are not in the package (they are under the SDP
# license): scripts/target-sysroot copies them from your SDP to /usr/local/qnx-sysroot.
#
# License: GPL-3.0-or-later; the run-time (libgnat, libgnarl, libgcc) has the GCC Runtime
# Library Exception 3.1, so programs compiled with it keep their own license.
VERSION=14.3.0
TARBALL=https://ftp.gnu.org/gnu/gcc/gcc-14.3.0/gcc-14.3.0.tar.xz
SHA256=e0dc77297625631ac8e50fa92fffefe899a4eb702592da5c32ef04e2293aca3a
BUILDSYS=custom
DEPS="gnat-runtime gprbuild gmp mpfr mpc libiconv zlib zstd"
# as and ld are run, not linked. A program links with the Ada run-time: the static one
# (the default) and libgcc.a are in this component's -dev package, as every *.a; the
# shared one (gnatbind -shared) is the gnat-runtime component's, which adalib/libgnat.so
# points to. Without them gnatmake and gprbuild stop at "cannot find -lgnat".
RUNTIME_DEPS="binutils gnat-runtime gnat-dev"
. "$WS/ports/gprbuild/files/ada-env.sh"
_GP="$PREFIX/gnat"

do_patch() {
  local p f
  # the target support of the cross compiler
  for p in "$WS"/ports/gnat-cross/patches/*.patch; do
    patch -d "$SRCROOT" -p1 -s < "$p" || { echo "!! $(basename "$p")"; return 1; }; done
  # The cross compiler reads an SDP tree (<sysroot>/<arch>/lib and .../usr/lib); on the target
  # everything is in <sysroot>/usr/lib (scripts/target-sysroot).
  for f in aarch64/aarch64-nto.h i386/x86_64-nto.h; do
    sed -i -E -e 's,"/(aarch64le|x86_64)/lib/","/lib/",; s,"/(aarch64le|x86_64)/usr/lib/","/usr/lib/",' \
      -e 's,-rpath-link %R/(aarch64le|x86_64)/lib:%R/(aarch64le|x86_64)/usr/lib,-rpath-link %R/usr/lib:'"$PREFIX/lib"',' \
      "$SRCROOT/gcc/config/$f" || return 1
    ! grep -nE '"[^"]*(aarch64le|x86_64)/(usr/)?lib' "$SRCROOT/gcc/config/$f" || { echo "!! $f: SDP paths left"; return 1; }
  done
  # sys/platform.h of QNX defines __SIZE_T and others, which GCC's own stddef.h takes for "size_t
  # is there already" and then declares none. Use QNX's stddef.h, as the SDP's own GCC does.
  f="$SRCROOT/gcc/ginclude/stddef.h"
  { printf '#ifdef __QNX__\n#include_next <stddef.h>\n#else\n'; cat "$f"; printf '#endif /* !__QNX__ */\n'; } > "$f.new" \
    && mv "$f.new" "$f" || return 1
  # the driver's -mcpu=native code is wanted on every aarch64 host, but listed by system
  sed -i 's/^  aarch64\*-\*-freebsd\* | aarch64/  aarch64*-*-nto* | &/; s/^  aarch64\*-\*-nto\* |   /  aarch64*-*-nto* | /' "$SRCROOT/gcc/config.host"
  grep -q '^  aarch64\*-\*-nto\* | aarch64\*-\*-freebsd' "$SRCROOT/gcc/config.host" || return 1
  # QNX's dl_iterate_phdr passes a pointer to const, and GCC 14 refuses the other callback type
  sed -i 's/^phdr_callback (struct dl_phdr_info \*info,/phdr_callback (const struct dl_phdr_info *info,/' "$SRCROOT/libbacktrace/elf.c"
  grep -q '^phdr_callback (const struct' "$SRCROOT/libbacktrace/elf.c" || return 1
}

# Three compilers: GNAT 14 of this machine for the generators (gen_il, xsnamest); the GNAT
# cross compiler for the Ada and C parts; the SDP's C++ compiler for the C++ parts (the GNAT
# cross toolchain has none).
_env() {
  ada_env nogpr && ada_host_env "$B/hostbin" || return 1
  mkdir -p "$B/hostbin"
  # unversioned gnat tools of this machine: Make-generated.in calls "gnatmake"
  # q++ takes the argument of "-include FILE", "-MF FILE" and "-MT FILE" for one more input file:
  # hand these to the preprocessor by -Wp. Links end with the libgcc of the cross compiler: its C
  # and Ada objects call __aarch64_* atomic helpers that the SDP's libgcc does not have.
  cat > "$B/hostbin/qnx-c++" <<EOF
#!/bin/bash
a=() link=("$ADA_CROSS/lib/gcc/$QNX_TRIPLE/$VERSION/libgcc.a")
while [ \$# -gt 0 ]; do
  case \$1 in -c|-S|-E|-M|-MM|-v|-V*|--version|-print*|-dump*) link=() ;; esac
  case \$1 in
    -include|-MT|-MQ) a+=("-Wp,\$1,\$2"); shift ;;
    -MF) a+=("-Wp,-MMD,\$2"); shift ;;
    -MMD) ;;
    -MP) a+=(-Wp,-MP) ;;
    -static-libstdc++|-static-libgcc) ;;  # QNX's C++ library is shared; q++ knows neither option
    *) a+=("\$1") ;;
  esac
  shift
done
exec q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE "\${a[@]}" "\${link[@]}"
EOF
  chmod +x "$B/hostbin/qnx-c++"
  export PATH="$B/hostbin:$PATH"
  # libiberty takes spawnve and spawnvpe for those of Cygwin and Windows (_P_NOWAITO, other
  # arguments); QNX's are different functions of the same names. Without them it uses fork and exec.
  export ac_cv_func_spawnve=no ac_cv_func_spawnvpe=no
}
# the flags of configure, once more for the Ada tools
_flags() {
  _M="$QNX_PREFIX_MAP_FLAGS -ffile-prefix-map=$S=gcc-$VERSION -ffile-prefix-map=$B=gcc-build"
  # -lsocket: libbacktrace calls sysctl
  _L="$(ada_ldflags) -lsocket"
}
do_configure() {
  rm -rf "$B"; mkdir -p "$B/hostbin" "$B/obj" && _env && cd "$B/obj" || return 1
  _flags
  # -include stddef.h: gmp.h asks only for size_t, which the stddef.h of the cross compiler does
  # not declare after a QNX header (see do_patch)
  local D="$STAGE_SYSROOT$PREFIX"
  env -u CPPFLAGS -u LDFLAGS \
    CC="$QNX_TRIPLE-gcc -D_QNX_SOURCE -include stddef.h" CXX="$B/hostbin/qnx-c++" CC_FOR_BUILD=gcc CXX_FOR_BUILD=g++ \
    CFLAGS="-O2 $_M" CXXFLAGS="-O2 $_M" ADAFLAGS="$_M" LDFLAGS="$_L" \
    "$S/configure" --build="$("$S/config.guess")" --host="$QNX_TRIPLE" --target="$QNX_TRIPLE" \
      --prefix="$_GP" --with-sysroot="$PREFIX/qnx-sysroot" --with-build-sysroot="$QNX_TARGET" \
      --enable-languages=c,ada --enable-shared --enable-threads=posix --disable-multilib --disable-nls \
      --disable-bootstrap --enable-default-pie --enable-default-ssp --with-gnu-as --with-gnu-ld \
      --disable-lto --disable-plugin --disable-libcc1 --disable-libssp --disable-libquadmath --disable-libgomp \
      --disable-libatomic --disable-libsanitizer --disable-libitm --disable-libvtv --disable-libstdcxx \
      --enable-checking=release --with-gmp="$D" --with-mpfr="$D" --with-mpc="$D" --with-system-zlib --with-zstd="$D" \
      --disable-rpath --with-stage1-ldflags= --with-boot-ldflags= --without-isl \
      --with-pkgversion="openqnx-oss GNAT for QNX 8.0"
}
do_build() {
  _env && _flags && cd "$B/obj" || return 1
  export gcc_cv_libc_provides_ssp=yes
  # selftests would run the target's compiler here
  make -k -j"$(nproc)" SELFTEST_TARGETS= all-gcc && make configure-gnattools \
    && make -C gnattools CC="$QNX_TRIPLE-gcc -D_QNX_SOURCE" CXX="$B/hostbin/qnx-c++" CFLAGS="-O2 $_M" \
         ADAFLAGS="-gnatpg -gnata $_M" LDFLAGS="$_L" gnattools-cross
}
do_install() {
  _env && cd "$B/obj" || return 1
  local X="$ADA_CROSS/lib/gcc/$QNX_TRIPLE/$VERSION" D="$STAGE$_GP" L t f
  L="$D/lib/gcc/$QNX_TRIPLE/$VERSION"
  # (the Ada library itself is not built here: ignore its missing install)
  make SELFTEST_TARGETS= DESTDIR="$STAGE" install-gcc || return 1
  for t in gnat gnatmake gnatbind gnatlink gnatls gnatprep gnatchop gnatclean gnatkr gnatname; do
    [ -x "$D/bin/$t" ] || install -m755 "gcc/$t" "$D/bin/$t" || return 1; done
  # the run-time of the cross compiler: same source, same target
  mkdir -p "$L" && cp -a "$X/adalib" "$X/adainclude" "$X"/crt*.o "$X"/libgcc*.a "$X/ada_target_properties" "$L/" || return 1
  # limits.h: this build does not see the system's and installs one that stops there; the cross
  # compiler's goes on to QNX's limits.h (PATH_MAX and others)
  cp "$X/include/limits.h" "$X/include/syslimits.h" "$L/include/" || return 1
  # the shared run-time is the gnat-runtime component's
  for f in "$L"/adalib/lib*.so; do
    t=$(basename "$f"); case $t in libgnat-*|libgnarl-*) ln -sfn "$PREFIX/lib/$t" "$f";; esac; done
  # assembler and linker: binutils
  mkdir -p "$D/$QNX_TRIPLE/bin"
  for t in as ld ld.bfd ar nm ranlib objdump objcopy strip readelf; do
    ln -sfn "$PREFIX/bin/$t" "$D/$QNX_TRIPLE/bin/$t"; done
  rm -rf "$D/share/info" "$D/share/man/man7" "$D/lib/gcc/$QNX_TRIPLE/$VERSION/install-tools" "$D/libexec/gcc/$QNX_TRIPLE/$VERSION/install-tools"
  ada_check_installed || return 1
  # no debug sections, as every other package
  find "$D/bin" "$D/libexec" -type f -perm -u+x | while read -r f; do "$QNX_TRIPLE-strip" "$f" 2>/dev/null || true; done
  install -Dm644 -t "$STAGE$PREFIX/share/doc/gnat" "$S/COPYING3" "$S/COPYING.RUNTIME"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
