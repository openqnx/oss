# qnx-posix-publish-subscribe 1.1.0

> QNX POSIX PubSub Service (qpp): publish and subscribe to topics and signals through files. LICENSE.md is Apache-2.0; README and source headers still say "All rights reserved".

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/qnx/qnx-posix-publish-subscribe.git (tag `v1.1.0`) |
| Build system | Meson |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_qnx_posix_publish_subscribe`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `qnx-posix-publish-subscribe`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`qnx-posix-publish-subscribe`](https://openqnx.github.io/oss/package/x86_64/qnx-posix-publish-subscribe.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/qnx-posix-publish-subscribe.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add qnx-posix-publish-subscribe` (dependencies come along); one version: `apk add qnx-posix-publish-subscribe=<version>` | `apk del qnx-posix-publish-subscribe` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install qnx-posix-publish-subscribe` (dependencies first) | `oss-get remove qnx-posix-publish-subscribe` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-qnx-posix-publish-subscribe && /usr/local/bin/qnx-port-tests/test_qnx_posix_publish_subscribe    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del qnx-posix-publish-subscribe qnx-test-qnx-posix-publish-subscribe
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/qnx-posix-publish-subscribe.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/qnx-posix-publish-subscribe.list
rm var/lib/manual/qnx-posix-publish-subscribe.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild qnx-posix-publish-subscribe` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v1.1.0 --recurse-submodules --shallow-submodules \
    https://github.com/qnx/qnx-posix-publish-subscribe.git src/qnx-posix-publish-subscribe
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/qnx-posix-publish-subscribe < ports/qnx-posix-publish-subscribe/patches/0001-json-libdir-option.patch
```

**[`0001-json-libdir-option.patch`](patches/0001-json-libdir-option.patch)** — Add a json_libdir option: link QNX's libjson by its path.

> qpp, the playback tools and echo-actuator use QNX's JSON library
> (<sys/json.h>, libjson.so.1 in the SDP's lib directory), found with
> cc.find_library('json'), that is "-ljson". Other JSON libraries are also
> named libjson; when one of them is in a directory the link line searches
> before the SDP's (a cross build's staging directory, for one), -ljson picks
> that one, which has none of the json_decoder_* and json_encoder_* functions
> the programs call.
>
> With -Djson_libdir=<the SDP's lib directory> the library is looked up in
> that directory first and linked by its full path. Without the option nothing
> changes.

Touches: `meson.build`, `meson.options` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/qnx-posix-publish-subscribe; B=build/$QNX_ARCH/qnx-posix-publish-subscribe; mkdir -p $B
```

```bash
do_install() {
  DESTDIR="$STAGE" ninja -C "$B" install || return 1
  install -Dm644 "$S/LICENSE.md" "$STAGE$PREFIX/share/licenses/qnx-posix-publish-subscribe/LICENSE.md"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- qnx-posix-publish-subscribe: QNX's POSIX publish/subscribe service. qpp                  the QNX POSIX PubSub Service: a resource manager (default mount point /dev/qpp, -m <path>) whose files are topics and signals. open()/read()/write()/poll() or echo and cat ("<file>?text") publish and subscribe; every file holds the value written last. With -c <catalog> it serves a COVESA VSS 3 signal catalog (value, .control and .metadata files); without -s, topics and directories are created at run time. sample-message-publisher, sample-message-subscriber, sample-signal-publisher, sample-signal-consumer upstream's examples of the binary interface echo-actuator        connector that simulates actuation: it copies what is written to a signal's control file to the signal playback-recorder, playback-connector, playback-tool record the events sent to qpp and replay them etc/signal_framework/signal_catalog.json, robot_catalog.json sample signal catalogs for qpp -c, and the sample configurations of the connectors and playback tools qpp registers its mount point in the path space, which needs root (or the PROCMGR_AID_PATHSPACE ability); the mount point must not exist yet. Values live in memory only: nothing is kept across a restart of qpp. v1.1.0 is commit b5ca892f37464bea4ff88db3fdbbb2cc651da6a8.
- Upstream has two builds: QNX recursive makefiles (the top Makefile includes recurse.mk) and Meson, which its README gives for building on a QNX target. Meson is the one that fits here: - it builds out of the source tree, with this workspace's cross file. The recursive makefiles put their objects into variant directories inside the source (qpp/nto/x86_64/o, qpp/nto/aarch64/o.le, ...), and both architectures are built from one source tree here; - the makefile tree also has build-machine variants (lib/libqpp/linux/x86_64, lib/libplayback/linux/x86_64, playback/playback-tool/linux), which are no part of a QNX package; - "meson install" gives the bin/ and etc/signal_framework/ layout. The usage messages (the *.use files) are in both builds: Meson compiles them into each program's QNX_usage section with generate_use.py (python3 on the build machine), so "use qpp" works as well as "qpp -h".
- meson.build asks for meson >= 1.10, newer than the build image's default
- No DEPS: the libraries are the SDP's own -- libjson (<sys/json.h>), libslog2 (<sys/slog2.h>) and libsocket. json_libdir (patch 0001): the SDP's libjson is not the only library of that name. The libjson component of this workspace (another JSON parser) installs a libjson.so into the staging lib directory, which every link line here searches before the SDP's. QNX_TARGET_SDP is the SDP's target directory itself (QNX_TARGET is the link sysroot that has the staged libraries on top). On a target the same holds for the loader: qpp needs QNX's libjson.so.1, and a libjson.so.1 of another library that is found first keeps it from starting.
- The license text: upstream's LICENSE.md is Apache-2.0, while the notice at the top of its README, meson.build and source files was not updated to it.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH qnx-posix-publish-subscribe`.

### 5. What it installs

16 files under `/usr/local`, 9 programs.

```
/usr/local/bin/echo-actuator
/usr/local/bin/playback-connector
/usr/local/bin/playback-recorder
/usr/local/bin/playback-tool
/usr/local/bin/qpp
/usr/local/bin/sample-message-publisher
/usr/local/bin/sample-message-subscriber
/usr/local/bin/sample-signal-consumer
/usr/local/bin/sample-signal-publisher
```

The complete list is `stage/<arch>/.manifest/qnx-posix-publish-subscribe` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa qnx-posix-publish-subscribe
ls dists/8.0/*/ | grep '^qnx-posix-publish-subscribe-'
```

This writes `qnx-posix-publish-subscribe-<ver>-r0.tar.gz` (run time) and `qnx-posix-publish-subscribe-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add qnx-posix-publish-subscribe
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/qnx-posix-publish-subscribe-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/qnx-posix-publish-subscribe-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_qnx_posix_publish_subscribe`](../../tests/src/) links qnx-posix-publish-subscribe the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-qnx-posix-publish-subscribe`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-qnx-posix-publish-subscribe
/usr/local/bin/qnx-port-tests/test_qnx_posix_publish_subscribe
```

```
== qnx-posix-publish-subscribe ==
  ok   ...
PASS qnx-posix-publish-subscribe
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_qnx_posix_publish_subscribe` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_qnx_posix_publish_subscribe`](../../tests/src/) -- a program linked against qnx-posix-publish-subscribe the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - the test's mount point /dev/qpptest<pid> is free
   - qpp -m <mount>: the mount point appears as a directory
   - a second qpp on the same mount point refuses to start
   - mkdir creates a directory
   - mkdir of an existing directory: EEXIST
   - a topic that does not exist: ENOENT
   - open(O_CREAT) of \"fruit?datatype=string\" creates the topic
   - O_CREAT|O_EXCL on an existing topic: EEXIST
   - \"?datatype=int32\" on a string topic: EINVAL
   - readdir lists the topic and its hidden metadata file
   - .fruit.metadata is JSON with the datatype and the type \"topic\"
   - \"?metadata=datatype\" reads \"string\"
   - two subscribers open the topic
   - before the first message: poll times out and read returns 0
   - a message from another process wakes subscriber 1 in poll(); it reads \"Apple\"
   - the publisher's write returned the message size
   - subscriber 2 reads the same message
   - a message is delivered once: no POLLIN, read returns 0
   - two more messages are written
   - subscriber 1 reads the last one only
   - subscriber 2 reads the last one, too
   - a subscriber that opens the topic later reads the last message
   - lseek(0, SEEK_SET) makes the value readable again
   - a read buffer smaller than the value: ENOBUFS
   - a string without its NUL: EBADMSG
   - ... and 37 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qnx-posix-publish-subscribe 1.1.0-r0 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/qnx-posix-publish-subscribe-1.1.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | qnx-posix-publish-subscribe 1.1.0-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/x86_64/qnx-posix-publish-subscribe-1.1.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.1.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add qnx-posix-publish-subscribe=<version>`), sources in `ported/qnx-posix-publish-subscribe/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates qnx-posix-publish-subscribe`; port one with `scripts/port-update qnx-posix-publish-subscribe`.

<details><summary>recipe.sh</summary>

```bash
# qnx-posix-publish-subscribe: QNX's POSIX publish/subscribe service.
#
#   qpp                  the QNX POSIX PubSub Service: a resource manager
#                        (default mount point /dev/qpp, -m <path>) whose files
#                        are topics and signals. open()/read()/write()/poll()
#                        or echo and cat ("<file>?text") publish and subscribe;
#                        every file holds the value written last. With
#                        -c <catalog> it serves a COVESA VSS 3 signal catalog
#                        (value, .control and .metadata files); without -s,
#                        topics and directories are created at run time.
#   sample-message-publisher, sample-message-subscriber,
#   sample-signal-publisher, sample-signal-consumer
#                        upstream's examples of the binary interface
#   echo-actuator        connector that simulates actuation: it copies what
#                        is written to a signal's control file to the signal
#   playback-recorder, playback-connector, playback-tool
#                        record the events sent to qpp and replay them
#   etc/signal_framework/signal_catalog.json, robot_catalog.json
#                        sample signal catalogs for qpp -c, and the sample
#                        configurations of the connectors and playback tools
#
# qpp registers its mount point in the path space, which needs root (or the
# PROCMGR_AID_PATHSPACE ability); the mount point must not exist yet. Values
# live in memory only: nothing is kept across a restart of qpp.
#
# v1.1.0 is commit b5ca892f37464bea4ff88db3fdbbb2cc651da6a8.
VERSION=1.1.0; GIT=https://github.com/qnx/qnx-posix-publish-subscribe.git; REF=v1.1.0
# Upstream has two builds: QNX recursive makefiles (the top Makefile includes
# recurse.mk) and Meson, which its README gives for building on a QNX target.
# Meson is the one that fits here:
#  - it builds out of the source tree, with this workspace's cross file. The
#    recursive makefiles put their objects into variant directories inside the
#    source (qpp/nto/x86_64/o, qpp/nto/aarch64/o.le, ...), and both
#    architectures are built from one source tree here;
#  - the makefile tree also has build-machine variants (lib/libqpp/linux/x86_64,
#    lib/libplayback/linux/x86_64, playback/playback-tool/linux), which are no
#    part of a QNX package;
#  - "meson install" gives the bin/ and etc/signal_framework/ layout.
# The usage messages (the *.use files) are in both builds: Meson compiles them
# into each program's QNX_usage section with generate_use.py (python3 on the
# build machine), so "use qpp" works as well as "qpp -h".
BUILDSYS=meson
# meson.build asks for meson >= 1.10, newer than the build image's default
HOSTTOOLS_NEW=1
# No DEPS: the libraries are the SDP's own -- libjson (<sys/json.h>), libslog2
# (<sys/slog2.h>) and libsocket.
# json_libdir (patch 0001): the SDP's libjson is not the only library of that
# name. The libjson component of this workspace (another JSON parser) installs
# a libjson.so into the staging lib directory, which every link line here
# searches before the SDP's. QNX_TARGET_SDP is the SDP's target directory
# itself (QNX_TARGET is the link sysroot that has the staged libraries on top).
# On a target the same holds for the loader: qpp needs QNX's libjson.so.1, and
# a libjson.so.1 of another library that is found first keeps it from starting.
MESON_ARGS_EXTRA=( -Djson_libdir="$QNX_TARGET_SDP/$QNX_ARCH/lib" )
# The license text: upstream's LICENSE.md is Apache-2.0, while the notice at
# the top of its README, meson.build and source files was not updated to it.
do_install() {
  DESTDIR="$STAGE" ninja -C "$B" install || return 1
  install -Dm644 "$S/LICENSE.md" "$STAGE$PREFIX/share/licenses/qnx-posix-publish-subscribe/LICENSE.md"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
