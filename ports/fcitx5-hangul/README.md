# fcitx5-hangul 5.1.11

> Korean (Hangul) input method for fcitx5, built on libhangul: Hangul composition, Hanja conversion, symbols

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/fcitx/fcitx5-hangul.git (tag `5.1.11`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`fcitx5`](../fcitx5/) [`libhangul`](../libhangul/) [`extra-cmake-modules`](../extra-cmake-modules/) |
| Run-time dependencies | [`fcitx5`](../fcitx5/) [`libhangul`](../libhangul/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_fcitx5_hangul`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `fcitx5-hangul`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`fcitx5-hangul`](https://openqnx.github.io/oss/package/x86_64/fcitx5-hangul.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/fcitx5-hangul.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add fcitx5-hangul` (dependencies come along); one version: `apk add fcitx5-hangul=<version>` | `apk del fcitx5-hangul` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install fcitx5-hangul` (dependencies first) | `oss-get remove fcitx5-hangul` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-fcitx5-hangul && /usr/local/bin/qnx-port-tests/test_fcitx5_hangul    # its on-target test, from tests-8.0.6-<arch>
apk del fcitx5-hangul qnx-test-fcitx5-hangul
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/fcitx5-hangul.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/fcitx5-hangul.list
rm var/lib/manual/fcitx5-hangul.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild fcitx5-hangul` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (65 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild fcitx5 libhangul extra-cmake-modules
```

<details><summary>Full build chain (65)</summary>

[`aspell`](../aspell/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`cairo`](../cairo/) [`dbus`](../dbus/) [`enchant`](../enchant/) [`expat`](../expat/) [`extra-cmake-modules`](../extra-cmake-modules/) [`fcitx5`](../fcitx5/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdbm`](../gdbm/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`graphite2`](../graphite2/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`iso-codes`](../iso-codes/) [`libffi`](../libffi/) [`libhangul`](../libhangul/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`librsvg`](../librsvg/) [`libunistring`](../libunistring/) [`libuuid`](../libuuid/) [`libuv`](../libuv/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxft`](../libxft/) [`libxkbcommon`](../libxkbcommon/) [`libxkbcommon-x11`](../libxkbcommon-x11/) [`libxkbfile`](../libxkbfile/) [`libxml2`](../libxml2/) [`libxrender`](../libxrender/) [`lzo`](../lzo/) [`ncurses`](../ncurses/) [`nlohmann_json`](../nlohmann_json/) [`openssl`](../openssl/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`rust`](../rust/) [`sqlite`](../sqlite/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`xcb-imdkit`](../xcb-imdkit/) [`xcb-proto`](../xcb-proto/) [`xcb-util`](../xcb-util/) [`xcb-util-keysyms`](../xcb-util-keysyms/) [`xcb-util-wm`](../xcb-util-wm/) [`xkeyboard-config`](../xkeyboard-config/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 5.1.11 --recurse-submodules --shallow-submodules \
    https://github.com/fcitx/fcitx5-hangul.git src/fcitx5-hangul
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/fcitx5-hangul; B=build/$QNX_ARCH/fcitx5-hangul; mkdir -p $B
```

```bash
do_configure() {
  mkdir -p "$B/qnx-pc" && cat > "$B/qnx-pc/libhangul.pc" <<PC || return 1
prefix=$PREFIX
libdir=\${prefix}/lib
includedir=\${prefix}/include

Name: libhangul
Description: Hangul input library
Version: $_HANGUL_VERSION
Libs: -L\${libdir} -lhangul
Cflags: -I\${includedir}/hangul-1.0
PC
  PKG_CONFIG_PATH="$B/qnx-pc${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}" \
  cmake -S "$S" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -DENABLE_TEST=OFF
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- fcitx5-hangul: the Korean input method of fcitx5 -- an add-on that composes Hangul syllables from key presses with libhangul (2-set, 2-set old Hangul, 3-set 390/final/no-shift, romaja and other keyboards), converts to Hanja from libhangul's table (the Hanja key or F9) and offers a symbol table.
- extra-cmake-modules: build time only.
- libhangul is looked for through pkg-config, but the CMake build of libhangul 0.2 (ports/libhangul) installs no libhangul.pc, and the imported target of the CMake package it does install is named "hangul" -- the name of this add-on's own target. A libhangul.pc for this build only, written into the build directory, describes the staged library; its version is the one ports/libhangul builds (0.2 and later switch on the code for the newer API). The test is a build-tree program that needs a running fcitx5.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH fcitx5-hangul`.

### 5. What it installs

45 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/fcitx5-hangul` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa fcitx5-hangul
ls dists/8.0/*/ | grep '^fcitx5-hangul-'
```

This writes `fcitx5-hangul-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add fcitx5-hangul
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/fcitx5-hangul-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/fcitx5-hangul-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_fcitx5_hangul`](../../tests/src/) links fcitx5-hangul the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-fcitx5-hangul`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-fcitx5-hangul
/usr/local/bin/qnx-port-tests/test_fcitx5_hangul
```

```
== fcitx5-hangul ==
  ok   ...
PASS fcitx5-hangul
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_fcitx5_hangul` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_fcitx5_hangul`](../../tests/src/) -- a program linked against fcitx5-hangul the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - the hangul add-on loads
   - the test front end is loaded
   - input method \"hangul\" is registered for the language ko
   - an input context is created through the test front end
   - Control+space is taken as the trigger key
   - the input context now uses hangul
   - r: the engine takes the key, preedit is the consonant ㄱ
   - r k: preedit is 가
   - r k s: preedit is 간, nothing committed yet
   - r k s k: 가 is committed and 나 is composing (the final consonant moved on)
   - Backspace: 나 becomes ㄴ
   - Backspace again: the composition is empty
   - Backspace with nothing composing is left to the program
   - dkssudgktpdy: 안녕하세 committed, 요 composing
   - one commit per finished syllable
   - Space commits the composing syllable: 안녕하세요
   - the Space key itself is left to the program
   - Shift+q: ㅃ
   - Shift+q k: 빠
   - Shift+o after a syllable: 빠 committed, ㅒ composing
   - r h k: ㅗ + ㅏ combine to 과
   - e k f r: the finals ㄹ + ㄱ combine to 닭
   - both syllables were committed
   - Control+a: 하 is committed, the key goes to the program
   - g k s: preedit is 한
   - ... and 8 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcitx5-hangul 5.1.11-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/fcitx5-hangul-5.1.11-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcitx5-hangul 5.1.11-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/fcitx5-hangul-5.1.11-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcitx5-hangul 5.1.11-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/fcitx5-hangul-5.1.11-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcitx5-hangul 5.1.11-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/fcitx5-hangul-5.1.11-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.1.11**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add fcitx5-hangul=<version>`), sources in `ported/fcitx5-hangul/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates fcitx5-hangul`; port one with `scripts/port-update fcitx5-hangul`.

<details><summary>recipe.sh</summary>

```bash
# fcitx5-hangul: the Korean input method of fcitx5 -- an add-on that composes
# Hangul syllables from key presses with libhangul (2-set, 2-set old Hangul,
# 3-set 390/final/no-shift, romaja and other keyboards), converts to Hanja
# from libhangul's table (the Hanja key or F9) and offers a symbol table.
VERSION=5.1.11; GIT=https://github.com/fcitx/fcitx5-hangul.git; REF=5.1.11
# extra-cmake-modules: build time only.
DEPS="fcitx5 libhangul extra-cmake-modules"
BUILDSYS=cmake
# libhangul is looked for through pkg-config, but the CMake build of libhangul
# 0.2 (ports/libhangul) installs no libhangul.pc, and the imported target of
# the CMake package it does install is named "hangul" -- the name of this
# add-on's own target. A libhangul.pc for this build only, written into the
# build directory, describes the staged library; its version is the one
# ports/libhangul builds (0.2 and later switch on the code for the newer API).
# The test is a build-tree program that needs a running fcitx5.
_HANGUL_VERSION=$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/libhangul/recipe.sh")
do_configure() {
  mkdir -p "$B/qnx-pc" && cat > "$B/qnx-pc/libhangul.pc" <<PC || return 1
prefix=$PREFIX
libdir=\${prefix}/lib
includedir=\${prefix}/include

Name: libhangul
Description: Hangul input library
Version: $_HANGUL_VERSION
Libs: -L\${libdir} -lhangul
Cflags: -I\${includedir}/hangul-1.0
PC
  PKG_CONFIG_PATH="$B/qnx-pc${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}" \
  cmake -S "$S" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -DENABLE_TEST=OFF
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
