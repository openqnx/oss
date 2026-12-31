# re2c 4.6

> Lexer generator for C, C++, Go, Rust and other languages

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/skvadrik/re2c/releases/download/4.6/re2c-4.6.tar.xz |
| SHA-256 | `75bf2696445e831d0d44e0d9f2909eeffc18c09757f222b2fb025f7e59fe130b` |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_re2c`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `re2c` (programs, shared libraries, run-time data) and `re2c-dev` (headers, pkg-config/CMake files, static libraries; needs `re2c`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`re2c`](https://openqnx.github.io/oss/package/x86_64/re2c.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/re2c.html)) · [`re2c-dev`](https://openqnx.github.io/oss/package/x86_64/re2c-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/re2c-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add re2c` (dependencies come along); one version: `apk add re2c=<version>` | `apk del re2c` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install re2c` (dependencies first) | `oss-get remove re2c` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`re2c-dev` the same way, by its own name (`apk add re2c-dev`, `oss-get install re2c-dev`, by hand with its own file and list `re2c-dev.list`); remove it before `re2c`, which it needs.

```sh
# on the QNX target, as root
apk add re2c re2c-dev
apk add qnx-test-re2c && /usr/local/bin/qnx-port-tests/test_re2c    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del re2c re2c-dev qnx-test-re2c
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/re2c.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/re2c.list
rm var/lib/manual/re2c.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild re2c` performs exactly the same steps (2–5) in one command.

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
URL=https://github.com/skvadrik/re2c/releases/download/4.6/re2c-4.6.tar.xz
mkdir -p dist src/re2c
curl -fL -o dist/$(basename $URL) $URL
echo "75bf2696445e831d0d44e0d9f2909eeffc18c09757f222b2fb025f7e59fe130b  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/re2c --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/re2c && cd build/$QNX_ARCH/re2c
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/re2c/configure --host=$QNX_TRIPLE --prefix=/usr/local
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- re2c: generates fast lexers from regular expressions written in C, C++, Go, Rust and other source files (re2c, re2go, re2rust, ...).
- The release archive: it has the generated parsers and manual pages.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH re2c`.

### 5. What it installs

37 files under `/usr/local`, 11 programs.

```
/usr/local/bin/re2c
/usr/local/bin/re2d
/usr/local/bin/re2go
/usr/local/bin/re2hs
/usr/local/bin/re2js
/usr/local/bin/re2ocaml
/usr/local/bin/re2py
/usr/local/bin/re2rust
/usr/local/bin/re2swift
/usr/local/bin/re2v
/usr/local/bin/re2zig
```

The complete list is `stage/<arch>/.manifest/re2c` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa re2c
ls dists/8.0/*/ | grep '^re2c-'
```

This writes `re2c-<ver>-r0.tar.gz` (run time) and `re2c-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add re2c
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/re2c-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/re2c-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_re2c`](../../tests/src/) links re2c the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-re2c`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-re2c
/usr/local/bin/qnx-port-tests/test_re2c
```

```
== re2c ==
  ok   ...
PASS re2c
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_re2c` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_re2c`](../../tests/src/) -- a program linked against re2c the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version
   - --help
   - C scanner
   - bit vectors
   - graph
   - a mistake is reported with its line
   - the Python scanner gives the right answers

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | re2c 4.6-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/re2c-4.6-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | re2c 4.6-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/re2c-4.6-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | re2c 4.6-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/re2c-4.6-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | re2c 4.6-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/re2c-4.6-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.6**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add re2c=<version>`), sources in `ported/re2c/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates re2c`; port one with `scripts/port-update re2c`.

<details><summary>recipe.sh</summary>

```bash
# re2c: generates fast lexers from regular expressions written in C, C++, Go,
# Rust and other source files (re2c, re2go, re2rust, ...).
VERSION=4.6
# The release archive: it has the generated parsers and manual pages.
TARBALL=https://github.com/skvadrik/re2c/releases/download/4.6/re2c-4.6.tar.xz
SHA256=75bf2696445e831d0d44e0d9f2909eeffc18c09757f222b2fb025f7e59fe130b
BUILDSYS=autotools
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
