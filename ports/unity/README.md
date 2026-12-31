# unity 2.7.0

> Unit testing framework for C, small enough for embedded targets (ThrowTheSwitch)

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/ThrowTheSwitch/Unity.git (tag `v2.7.0`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_unity`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `unity` (programs, shared libraries, run-time data) and `unity-dev` (headers, pkg-config/CMake files, static libraries; needs `unity`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`unity`](https://openqnx.github.io/oss/package/x86_64/unity.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/unity.html)) · [`unity-dev`](https://openqnx.github.io/oss/package/x86_64/unity-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/unity-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add unity` (dependencies come along); one version: `apk add unity=<version>` | `apk del unity` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install unity` (dependencies first) | `oss-get remove unity` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`unity-dev` the same way, by its own name (`apk add unity-dev`, `oss-get install unity-dev`, by hand with its own file and list `unity-dev.list`); remove it before `unity`, which it needs.

```sh
# on the QNX target, as root
apk add unity unity-dev
apk add qnx-test-unity && /usr/local/bin/qnx-port-tests/test_unity    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del unity unity-dev qnx-test-unity
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/unity.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/unity.list
rm var/lib/manual/unity.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild unity` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v2.7.0 --recurse-submodules --shallow-submodules \
    https://github.com/ThrowTheSwitch/Unity.git src/unity
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/unity; B=build/$QNX_ARCH/unity; mkdir -p $B
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  # The test runner generator, mock-friendly module generator and result
  # parsers (Ruby and Python scripts; run them with the ruby or python3
  # component, or on the development machine) and the documentation.
  mkdir -p "$STAGE$PREFIX/share/unity" "$STAGE$PREFIX/share/doc/unity" || return 1
  cp -R "$S/auto" "$STAGE$PREFIX/share/unity/" || return 1
  cp "$S"/docs/*.md "$STAGE$PREFIX/share/doc/unity/"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Unity (ThrowTheSwitch): unit testing for C in one source file, made for embedded projects. Not the game engine. Upstream's CMake build makes a static library (libunity.a) and exports it as unity::framework. The fixture extension (TEST_GROUP / TEST_SETUP, unity_fixture.h) and the memory extension it uses (unity_memory.h) are in the library too; a program that does not call them does not link them.
- UNITY_INCLUDE_DOUBLE: the library then has the comparison functions for double. The macros that call them (TEST_ASSERT_EQUAL_DOUBLE ...) are switched in the header: a test that wants them is compiled with -DUNITY_INCLUDE_DOUBLE as well. Without it nothing changes for the test.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH unity`.

### 5. What it installs

36 files under `/usr/local`, 5 headers.

The complete list is `stage/<arch>/.manifest/unity` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa unity
ls dists/8.0/*/ | grep '^unity-'
```

This writes `unity-<ver>-r0.tar.gz` (run time) and `unity-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add unity
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/unity-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/unity-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_unity`](../../tests/src/) links unity the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-unity`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-unity
/usr/local/bin/qnx-port-tests/test_unity
```

```
== unity ==
  ok   ...
PASS unity
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_unity` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_unity`](../../tests/src/) -- a program linked against unity the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - temporary file for the reports
   - three correct cases: 0 failures
   - setUp() and tearDown() ran for every case
   - two wrong assertions: 2 failures
   - summary of the first group
   - summary of the second group
   - the report names expected and actual value
   - double assertions are compiled in and can fail

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | unity 2.7.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/unity-2.7.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | unity 2.7.0-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/unity-2.7.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | unity 2.7.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/unity-2.7.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | unity 2.7.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/unity-2.7.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.7.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add unity=<version>`), sources in `ported/unity/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates unity`; port one with `scripts/port-update unity`.

<details><summary>recipe.sh</summary>

```bash
# Unity (ThrowTheSwitch): unit testing for C in one source file, made for
# embedded projects. Not the game engine. Upstream's CMake build makes a static
# library (libunity.a) and exports it as unity::framework.
# The fixture extension (TEST_GROUP / TEST_SETUP, unity_fixture.h) and the
# memory extension it uses (unity_memory.h) are in the library too; a program
# that does not call them does not link them.
VERSION=2.7.0; GIT=https://github.com/ThrowTheSwitch/Unity.git; REF=v2.7.0
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DUNITY_EXTENSION_FIXTURE=ON -DUNITY_EXTENSION_MEMORY=ON
                   -DCMAKE_POSITION_INDEPENDENT_CODE=ON )
# UNITY_INCLUDE_DOUBLE: the library then has the comparison functions for
# double. The macros that call them (TEST_ASSERT_EQUAL_DOUBLE ...) are switched
# in the header: a test that wants them is compiled with -DUNITY_INCLUDE_DOUBLE
# as well. Without it nothing changes for the test.
CMAKE_ARGS_EXTRA+=( "-DCMAKE_C_FLAGS=-DUNITY_INCLUDE_DOUBLE $QNX_PREFIX_MAP_FLAGS" )
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  # The test runner generator, mock-friendly module generator and result
  # parsers (Ruby and Python scripts; run them with the ruby or python3
  # component, or on the development machine) and the documentation.
  mkdir -p "$STAGE$PREFIX/share/unity" "$STAGE$PREFIX/share/doc/unity" || return 1
  cp -R "$S/auto" "$STAGE$PREFIX/share/unity/" || return 1
  cp "$S"/docs/*.md "$STAGE$PREFIX/share/doc/unity/"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
