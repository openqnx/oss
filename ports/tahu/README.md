# tahu 1.0.23

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/eclipse-tahu/tahu.git (tag `v1.0.23`) |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_tahu`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `tahu` (programs, shared libraries, run-time data) and `tahu-dev` (headers, pkg-config/CMake files, static libraries; needs `tahu`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`tahu`](https://openqnx.github.io/oss/package/x86_64/tahu.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/tahu.html)) · [`tahu-dev`](https://openqnx.github.io/oss/package/x86_64/tahu-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/tahu-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add tahu` (dependencies come along); one version: `apk add tahu=<version>` | `apk del tahu` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install tahu` (dependencies first) | `oss-get remove tahu` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`tahu-dev` the same way, by its own name (`apk add tahu-dev`, `oss-get install tahu-dev`, by hand with its own file and list `tahu-dev.list`); remove it before `tahu`, which it needs.

```sh
# on the QNX target, as root
apk add tahu tahu-dev
apk add qnx-test-tahu && /usr/local/bin/qnx-port-tests/test_tahu    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del tahu tahu-dev qnx-test-tahu
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/tahu.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/tahu.list
rm var/lib/manual/tahu.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild tahu` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v1.0.23 --recurse-submodules --shallow-submodules \
    https://github.com/eclipse-tahu/tahu.git src/tahu
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/tahu; B=build/$QNX_ARCH/tahu; mkdir -p $B
```

```bash
do_build() {
  rm -rf "$B" && mkdir -p "$B" && cp -a "$S/c/core/." "$B/" && cd "$B" || return 1
  make lib/libtahu.so CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET" \
       CFLAGS="-O2 -fPIC -D_QNX_SOURCE -Iinclude/" LDFLAGS="-shared -Wl,-soname,libtahu.so.1"
}
```

```bash
do_install() {
  install -d "$STAGE$PREFIX/lib" "$STAGE$PREFIX/include/tahu"
  install -m755 "$B/lib/libtahu.so" "$STAGE$PREFIX/lib/libtahu.so.$VERSION"
  ln -sfn libtahu.so.$VERSION "$STAGE$PREFIX/lib/libtahu.so.1" && ln -sfn libtahu.so.1 "$STAGE$PREFIX/lib/libtahu.so"
  install -m644 "$B"/include/*.h "$STAGE$PREFIX/include/tahu/"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- tahu: Eclipse Tahu, the reference implementation of Sparkplug B -- the C core library (c/core): building and reading Sparkplug payloads (protobuf, with the nanopb files Tahu carries) for an MQTT client such as mosquitto or Paho. Only the C library is built; the Java, Python, JavaScript and C# versions and the examples are not. Upstream's Makefile has no install step and names no soname: the library is linked here as libtahu.so.1 and the headers go to include/tahu/ (among them nanopb's pb.h, which must not shadow another nanopb in include/).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH tahu`.

### 5. What it installs

9 files under `/usr/local`: 3 shared-library entries, 6 headers.

```
/usr/local/lib/libtahu.so
/usr/local/lib/libtahu.so.1
/usr/local/lib/libtahu.so.1.0.23
```

The complete list is `stage/<arch>/.manifest/tahu` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa tahu
ls dists/8.0/*/ | grep '^tahu-'
```

This writes `tahu-<ver>-r0.tar.gz` (run time) and `tahu-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add tahu
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/tahu-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/tahu-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_tahu`](../../tests/src/) links tahu the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-tahu`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-tahu
/usr/local/bin/qnx-port-tests/test_tahu
```

```
== tahu ==
  ok   ...
PASS tahu
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_tahu` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_tahu`](../../tests/src/) -- a program linked against tahu the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - a payload is started
   - the first sequence number is 0
   - three metrics are added
   - the payload is encoded
   - and decoded again
   - Temperature is 215
   - Running is true and Rate is 3.5
   - after 255 the sequence number starts at 0 again

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tahu 1.0.23-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/tahu-1.0.23-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tahu 1.0.23-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/tahu-1.0.23-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tahu 1.0.23-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/tahu-1.0.23-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tahu 1.0.23-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/tahu-1.0.23-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.0.23**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add tahu=<version>`), sources in `ported/tahu/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates tahu`; port one with `scripts/port-update tahu`.

<details><summary>recipe.sh</summary>

```bash
# tahu: Eclipse Tahu, the reference implementation of Sparkplug B -- the C core
# library (c/core): building and reading Sparkplug payloads (protobuf, with the
# nanopb files Tahu carries) for an MQTT client such as mosquitto or Paho.
# Only the C library is built; the Java, Python, JavaScript and C# versions and the
# examples are not. Upstream's Makefile has no install step and names no soname:
# the library is linked here as libtahu.so.1 and the headers go to include/tahu/
# (among them nanopb's pb.h, which must not shadow another nanopb in include/).
VERSION=1.0.23; GIT=https://github.com/eclipse-tahu/tahu.git; REF=v1.0.23
DEPS=""
BUILDSYS=custom
do_build() {
  rm -rf "$B" && mkdir -p "$B" && cp -a "$S/c/core/." "$B/" && cd "$B" || return 1
  make lib/libtahu.so CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET" \
       CFLAGS="-O2 -fPIC -D_QNX_SOURCE -Iinclude/" LDFLAGS="-shared -Wl,-soname,libtahu.so.1"
}
do_install() {
  install -d "$STAGE$PREFIX/lib" "$STAGE$PREFIX/include/tahu"
  install -m755 "$B/lib/libtahu.so" "$STAGE$PREFIX/lib/libtahu.so.$VERSION"
  ln -sfn libtahu.so.$VERSION "$STAGE$PREFIX/lib/libtahu.so.1" && ln -sfn libtahu.so.1 "$STAGE$PREFIX/lib/libtahu.so"
  install -m644 "$B"/include/*.h "$STAGE$PREFIX/include/tahu/"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
