# aspell-en 2026.02.25

> English dictionaries for GNU Aspell (SCOWL): en_US, en_GB, en_CA, en_AU

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/en-wl/wordlist/releases/download/rel-2026.02.25/aspell6-en-2026.02.25-0.tar.bz2 |
| SHA-256 | `77a5cb437c45d1115f3b593802c20651d8c93803ed1073278dc1a1240016f10d` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`aspell`](../aspell/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_aspell_en`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `aspell-en` (programs, shared libraries, run-time data) and `aspell-en-dev` (headers, pkg-config/CMake files, static libraries; needs `aspell-en`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`aspell-en`](https://openqnx.github.io/oss/package/x86_64/aspell-en.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/aspell-en.html)) · [`aspell-en-dev`](https://openqnx.github.io/oss/package/x86_64/aspell-en-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/aspell-en-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add aspell-en` (dependencies come along); one version: `apk add aspell-en=<version>` | `apk del aspell-en` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install aspell-en` (dependencies first) | `oss-get remove aspell-en` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`aspell-en-dev` the same way, by its own name (`apk add aspell-en-dev`, `oss-get install aspell-en-dev`, by hand with its own file and list `aspell-en-dev.list`); remove it before `aspell-en`, which it needs.

```sh
# on the QNX target, as root
apk add aspell-en aspell-en-dev
apk add qnx-test-aspell-en && /usr/local/bin/qnx-port-tests/test_aspell_en    # its on-target test, from tests-8.0.6-<arch>
apk del aspell-en aspell-en-dev qnx-test-aspell-en
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/aspell-en.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/aspell-en.list
rm var/lib/manual/aspell-en.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild aspell-en` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild aspell
```

<details><summary>Full build chain (2)</summary>

[`aspell`](../aspell/) [`ncurses`](../ncurses/)
</details>

### 2. Get the upstream source

```bash
URL=https://github.com/en-wl/wordlist/releases/download/rel-2026.02.25/aspell6-en-2026.02.25-0.tar.bz2
mkdir -p dist src/aspell-en
curl -fL -o dist/$(basename $URL) $URL
echo "77a5cb437c45d1115f3b593802c20651d8c93803ed1073278dc1a1240016f10d  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/aspell-en --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/aspell-en; B=build/$QNX_ARCH/aspell-en; mkdir -p $B
```

```bash
do_patch() {
  local n="$SRCROOT/qnx-native" url f sum
  read -r url f sum <<<"$_NATIVE_ASPELL"
  mkdir -p "$n" "$WS/dist" || return 1
  [ -f "$WS/dist/$f" ] || curl -fsSL --retry 3 -o "$WS/dist/$f" "$url" ||
    curl -fsSL --retry 3 -o "$WS/dist/$f" "https://ftpmirror.gnu.org/gnu/aspell/$f" || return 1
  echo "$sum  $WS/dist/$f" | sha256sum -c --status || { echo "checksum mismatch: $f"; rm -f "$WS/dist/$f"; return 1; }
  mkdir -p "$n/src" && tar xzf "$WS/dist/$f" -C "$n/src" --strip-components=1 || return 1
  # Plain host compilers and no cross pkg-config: nothing of the QNX
  # environment may leak into the native build.
  ( cd "$n/src" && env -u CC -u CXX -u CPP -u CFLAGS -u CXXFLAGS -u CPPFLAGS -u LDFLAGS \
      -u PKG_CONFIG -u PKG_CONFIG_LIBDIR -u PKG_CONFIG_SYSROOT_DIR CC=gcc CXX=g++ \
      ./configure --prefix="$n/inst" --disable-shared --enable-static --disable-nls \
      --enable-curses=no --enable-compile-in-filters &&
    env -u CC -u CXX -u CFLAGS -u CXXFLAGS -u CPPFLAGS -u LDFLAGS make -j"$(nproc)" &&
    make install ) || return 1
  "$n/inst/bin/aspell" --version
}
```

```bash
do_build() {
  rm -rf "$B" && mkdir -p "$B" && cp -a "$S/." "$B/" && rm -rf "$B/qnx-native" || return 1
  local n="$SRCROOT/qnx-native/inst/bin"
  # --local-data-dir: the language data (en.dat, en_affix.dat, en_phonet.dat)
  # is read from the dictionary tree itself, never from the native aspell's.
  ( cd "$B" && ./configure --vars ASPELL="$n/aspell" PREZIP="$n/prezip-bin" ASPELL_FLAGS="--local-data-dir=$B" &&
    make -j"$(nproc)" )
}
```

```bash
do_install() {
  make -C "$B" install DESTDIR="$STAGE" dictdir="$PREFIX/lib/aspell-0.60" datadir="$PREFIX/lib/aspell-0.60" &&
  install -Dm644 "$S/Copyright" "$STAGE$PREFIX/share/doc/aspell-en/Copyright" &&
  install -Dm644 "$S/README" "$STAGE$PREFIX/share/doc/aspell-en/README"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- aspell-en: the English dictionaries for GNU Aspell, from SCOWL (Kevin Atkinson's word lists, release 2026.02.25) -- en_US, en_GB (-ise and -ize), en_CA, en_AU, with their variant and accent sub-dictionaries, the affix and phonetic (soundslike) data. Without a dictionary aspell, and Enchant's aspell provider on top of it, know no language at all: this is what makes spell checking work in gspell (Mousepad) and every Enchant user.
- aspell: the program and library that read these files (lib/aspell-0.60).
- The word lists ship compressed (.cwl, prezip) and Aspell reads compiled dictionaries (.rws), which only the aspell program makes ("aspell create master"). That program must run on the build machine, so a native aspell of the same release as the aspell component (0.60.8.3, pinned checksum) is built first, without NLS, curses or shared libraries, into the source tree. The compiled form depends on byte order and on the hash function (64-bit, aspell's default, as in the aspell component): both QNX targets are 64-bit little-endian like the build machine, so the same .rws files serve both; the on-target test checks words through the QNX aspell against them.
- The dictionary's own configure asks the aspell it is given where dictionaries go; the native one would answer with its build prefix, so the target's directories (the aspell component's dict-dir and data-dir, both $PREFIX/lib/aspell-0.60) are passed to make instead.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH aspell-en`.

### 5. What it installs

91 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/aspell-en` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa aspell-en
ls dists/8.0/*/ | grep '^aspell-en-'
```

This writes `aspell-en-<ver>-r0.tar.gz` (run time) and `aspell-en-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add aspell-en
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/aspell-en-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/aspell-en-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_aspell_en`](../../tests/src/) links aspell-en the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-aspell-en`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-aspell-en
/usr/local/bin/qnx-port-tests/test_aspell_en
```

```
== aspell-en ==
  ok   ...
PASS aspell-en
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_aspell_en` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_aspell_en`](../../tests/src/) -- a program linked against aspell-en the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - dictionaries and language data in …
   - aspell dicts: … entries (en, en_US, en_GB, en_GB-ize, en_CA, en_AU ...)
   - en_US list: 'recieve teh'
   - en_US: color/realize/center yes, colour/realise/centre flagged
   - en_GB: colour/realise/centre yes, color/realize/center flagged
   - en_GB-ize (Oxford): realize and colour yes, realise flagged
   - affixes: messages, received, spelling, dictionaries all known
   - ispell pipe mode (-a) banner
   - -a: 'recieve' -> suggestions include 'receive'
   - -a: 'teh' -> suggestions include 'the'
   - -a: 'hello' is correct (*)
   - phonetic soundslike: physics -> …
   - enchant-lsmod-2 -list-dicts: en_US and en_GB through aspell
   - enchant-2 -d en_US -l: 'recieve colour'
   - enchant-2 -d en_GB -l: 'recieve'

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | aspell-en 2026.02.25-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/aspell-en-2026.02.25-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | aspell-en 2026.02.25-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/aspell-en-2026.02.25-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | aspell-en 2026.02.25-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/aspell-en-2026.02.25-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | aspell-en 2026.02.25-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/aspell-en-2026.02.25-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2026.02.25**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add aspell-en=<version>`), sources in `ported/aspell-en/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates aspell-en`; port one with `scripts/port-update aspell-en`.

<details><summary>recipe.sh</summary>

```bash
# aspell-en: the English dictionaries for GNU Aspell, from SCOWL (Kevin
# Atkinson's word lists, release 2026.02.25) -- en_US, en_GB (-ise and -ize),
# en_CA, en_AU, with their variant and accent sub-dictionaries, the affix and
# phonetic (soundslike) data. Without a dictionary aspell, and Enchant's
# aspell provider on top of it, know no language at all: this is what makes
# spell checking work in gspell (Mousepad) and every Enchant user.
VERSION=2026.02.25
TARBALL=https://github.com/en-wl/wordlist/releases/download/rel-2026.02.25/aspell6-en-2026.02.25-0.tar.bz2
SHA256=77a5cb437c45d1115f3b593802c20651d8c93803ed1073278dc1a1240016f10d
# aspell: the program and library that read these files (lib/aspell-0.60).
DEPS="aspell"
RUNTIME_DEPS="aspell"
BUILDSYS=custom
# The word lists ship compressed (.cwl, prezip) and Aspell reads compiled
# dictionaries (.rws), which only the aspell program makes ("aspell create
# master"). That program must run on the build machine, so a native aspell of
# the same release as the aspell component (0.60.8.3, pinned checksum) is
# built first, without NLS, curses or shared libraries, into the source tree.
# The compiled form depends on byte order and on the hash function (64-bit,
# aspell's default, as in the aspell component): both QNX targets are 64-bit
# little-endian like the build machine, so the same .rws files serve both; the
# on-target test checks words through the QNX aspell against them.
_NATIVE_ASPELL="https://ftp.gnu.org/gnu/aspell/aspell-0.60.8.3.tar.gz aspell-0.60.8.3.tar.gz 0534eae11132405120d11e46bf595bd5dd189bc124ba77a5dd6aae861b48a162"
do_patch() {
  local n="$SRCROOT/qnx-native" url f sum
  read -r url f sum <<<"$_NATIVE_ASPELL"
  mkdir -p "$n" "$WS/dist" || return 1
  [ -f "$WS/dist/$f" ] || curl -fsSL --retry 3 -o "$WS/dist/$f" "$url" ||
    curl -fsSL --retry 3 -o "$WS/dist/$f" "https://ftpmirror.gnu.org/gnu/aspell/$f" || return 1
  echo "$sum  $WS/dist/$f" | sha256sum -c --status || { echo "checksum mismatch: $f"; rm -f "$WS/dist/$f"; return 1; }
  mkdir -p "$n/src" && tar xzf "$WS/dist/$f" -C "$n/src" --strip-components=1 || return 1
  # Plain host compilers and no cross pkg-config: nothing of the QNX
  # environment may leak into the native build.
  ( cd "$n/src" && env -u CC -u CXX -u CPP -u CFLAGS -u CXXFLAGS -u CPPFLAGS -u LDFLAGS \
      -u PKG_CONFIG -u PKG_CONFIG_LIBDIR -u PKG_CONFIG_SYSROOT_DIR CC=gcc CXX=g++ \
      ./configure --prefix="$n/inst" --disable-shared --enable-static --disable-nls \
      --enable-curses=no --enable-compile-in-filters &&
    env -u CC -u CXX -u CFLAGS -u CXXFLAGS -u CPPFLAGS -u LDFLAGS make -j"$(nproc)" &&
    make install ) || return 1
  "$n/inst/bin/aspell" --version
}
# The dictionary's own configure asks the aspell it is given where dictionaries
# go; the native one would answer with its build prefix, so the target's
# directories (the aspell component's dict-dir and data-dir, both
# $PREFIX/lib/aspell-0.60) are passed to make instead.
do_build() {
  rm -rf "$B" && mkdir -p "$B" && cp -a "$S/." "$B/" && rm -rf "$B/qnx-native" || return 1
  local n="$SRCROOT/qnx-native/inst/bin"
  # --local-data-dir: the language data (en.dat, en_affix.dat, en_phonet.dat)
  # is read from the dictionary tree itself, never from the native aspell's.
  ( cd "$B" && ./configure --vars ASPELL="$n/aspell" PREZIP="$n/prezip-bin" ASPELL_FLAGS="--local-data-dir=$B" &&
    make -j"$(nproc)" )
}
do_install() {
  make -C "$B" install DESTDIR="$STAGE" dictdir="$PREFIX/lib/aspell-0.60" datadir="$PREFIX/lib/aspell-0.60" &&
  install -Dm644 "$S/Copyright" "$STAGE$PREFIX/share/doc/aspell-en/Copyright" &&
  install -Dm644 "$S/README" "$STAGE$PREFIX/share/doc/aspell-en/README"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
