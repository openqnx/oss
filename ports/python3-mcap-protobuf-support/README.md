# python3-mcap-protobuf-support 0.6.0

> Protocol Buffers message support for MCAP in Python: writer, decoder and reader

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/0a/a7/9ff7159b8fe081d2d658e1a6823b444b208dc91020d9fa43b7209a1a1cd2/mcap_protobuf_support-0.6.0-py3-none-any.whl |
| SHA-256 | `11318f7c51ad72ef595fb1e239c0d3ce6f76f1ae7bc79bbffac94065edd436a2` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-mcap`](../python3-mcap/) [`python3-protobuf`](../python3-protobuf/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_mcap`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-mcap-protobuf-support`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-mcap-protobuf-support`](https://openqnx.github.io/oss/package/x86_64/python3-mcap-protobuf-support.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-mcap-protobuf-support.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-mcap-protobuf-support` (dependencies come along); one version: `apk add python3-mcap-protobuf-support=<version>` | `apk del python3-mcap-protobuf-support` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-mcap-protobuf-support` (dependencies first) | `oss-get remove python3-mcap-protobuf-support` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-mcap && /usr/local/bin/qnx-port-tests/test_python3_mcap    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-mcap-protobuf-support qnx-test-python3-mcap
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-mcap-protobuf-support.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-mcap-protobuf-support.list
rm var/lib/manual/python3-mcap-protobuf-support.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-mcap-protobuf-support` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (20 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 python3-mcap python3-protobuf
```

<details><summary>Full build chain (20)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`lz4`](../lz4/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-lz4`](../python3-lz4/) [`python3-mcap`](../python3-mcap/) [`python3-protobuf`](../python3-protobuf/) [`python3-zstandard`](../python3-zstandard/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/0a/a7/9ff7159b8fe081d2d658e1a6823b444b208dc91020d9fa43b7209a1a1cd2/mcap_protobuf_support-0.6.0-py3-none-any.whl
mkdir -p dist src/python3-mcap-protobuf-support
curl -fL -o dist/$(basename $URL) $URL
echo "11318f7c51ad72ef595fb1e239c0d3ce6f76f1ae7bc79bbffac94065edd436a2  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-mcap-protobuf-support --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-mcap-protobuf-support; B=build/$QNX_ARCH/python3-mcap-protobuf-support; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() {
  qnx_py_install_pure || return 1
  install -Dm644 "$SRCROOT/LICENSE" "$STAGE$PREFIX/share/licenses/python3-mcap-protobuf-support/LICENSE"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- mcap-protobuf-support: Protocol Buffers messages in MCAP files -- mcap_protobuf.writer (registers a message's FileDescriptorSet as the channel schema and writes serialized messages), mcap_protobuf.decoder (a decoder factory that builds the message classes from the schema stored in the file) and mcap_protobuf.reader (read_protobuf_messages). Pure Python: the published wheel is installed as released (scripts/lib/pywheel.sh).
- Python modules are imported, not linked: what they need is named here (Requires-Dist: mcap >= 1.6.0, protobuf >= 4.25).
- The wheel carries no licence text: upstream's LICENSE (the same file for every package of the repository) is fetched from the release tag and installed with the package.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-mcap-protobuf-support`.

### 5. What it installs

11 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-mcap-protobuf-support` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-mcap-protobuf-support
ls dists/8.0/*/ | grep '^python3-mcap-protobuf-support-'
```

This writes `python3-mcap-protobuf-support-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-mcap-protobuf-support
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-mcap-protobuf-support-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-mcap-protobuf-support-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_mcap`](../../tests/src/) links python3-mcap-protobuf-support the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-mcap`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-mcap
/usr/local/bin/qnx-port-tests/test_python3_mcap
```

```
== python3-mcap-protobuf-support ==
  ok   ...
PASS python3-mcap-protobuf-support
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_mcap` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_mcap`](../../tests/src/) -- a program linked against python3-mcap-protobuf-support the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - package version is 1.7.0
   - reader: header of the hand-built file (profile 'prof', library 'byhand')
   - reader: hand-built file has 2 messages
   - reader: schema record fields
   - reader: channel record fields and metadata map
   - reader: first message (sequence 3, log 1000, publish 900)
   - reader: second message (sequence 4, log 2000)
   - reader: wrong magic raises McapError
   - writer: output starts and ends with the magic 89 4D 43 41 50 30 0D 0A
   - writer: header record bytes for profile 'p', library 'l'
   - writer: footer record (opcode 02, 20 bytes) precedes the closing magic
   - …: a file gets the seeking reader
   - …: statistics count 1000 messages, 1 schema, 2 channels, 1 attachment, 1 metadata
   - …: statistics give the time range 1000..1999
   - …: … chunks, all indexed
   - …: chunk indexes name the compression '…'
   - pad
   - …: channel /a has the schema, /b has none
   - …: topic /b in [1100, 1110) gives log times 1101..1109 odd
   - …: reverse order runs 1999 down to 1000
   - …: attachment note.txt read back
   - …: a stream that cannot seek gets the non-seeking reader
   - …: non-seeking reader gives the 500 messages of /a
   - …: a flipped byte in a chunk is detected
   - …: a flipped byte in a chunk is detected (…)
   - ... and 17 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-mcap 1.7.0-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/python3-mcap-1.7.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-mcap-protobuf-support 0.6.0-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/python3-mcap-protobuf-support-0.6.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-mcap-ros2-support 0.7.0-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/python3-mcap-ros2-support-0.7.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-mcap 1.7.0-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/python3-mcap-1.7.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-mcap-protobuf-support 0.6.0-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/python3-mcap-protobuf-support-0.6.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-mcap-ros2-support 0.7.0-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/python3-mcap-ros2-support-0.7.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.6.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-mcap-protobuf-support=<version>`), sources in `ported/python3-mcap-protobuf-support/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-mcap-protobuf-support`; port one with `scripts/port-update python3-mcap-protobuf-support`.

<details><summary>recipe.sh</summary>

```bash
# mcap-protobuf-support: Protocol Buffers messages in MCAP files --
# mcap_protobuf.writer (registers a message's FileDescriptorSet as the
# channel schema and writes serialized messages), mcap_protobuf.decoder (a
# decoder factory that builds the message classes from the schema stored in
# the file) and mcap_protobuf.reader (read_protobuf_messages). Pure Python:
# the published wheel is installed as released (scripts/lib/pywheel.sh).
VERSION=0.6.0
TARBALL=https://files.pythonhosted.org/packages/0a/a7/9ff7159b8fe081d2d658e1a6823b444b208dc91020d9fa43b7209a1a1cd2/mcap_protobuf_support-0.6.0-py3-none-any.whl
SHA256=11318f7c51ad72ef595fb1e239c0d3ce6f76f1ae7bc79bbffac94065edd436a2
DEPS="python3 python3-mcap python3-protobuf"
# Python modules are imported, not linked: what they need is named here
# (Requires-Dist: mcap >= 1.6.0, protobuf >= 4.25).
RUNTIME_DEPS="python3 python3-mcap python3-protobuf"
# The wheel carries no licence text: upstream's LICENSE (the same file for
# every package of the repository) is fetched from the release tag and
# installed with the package.
LICENSE_URL=https://raw.githubusercontent.com/foxglove/mcap/releases/python/mcap-protobuf-support/v$VERSION/LICENSE
LICENSE_SHA256=da11235665c17d4c1634072dae92b8ba1b38d6fdde2ccf19a6bbede33253f58d
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() {
  qnx_py_fetch_wheel || return 1
  { curl -fsSL -o "$SRCROOT/LICENSE" "$LICENSE_URL" && echo "$LICENSE_SHA256  $SRCROOT/LICENSE" | sha256sum -c --status; } \
    || { echo "licence text: download or checksum failed"; rm -rf "$SRCROOT"; return 1; }
}
do_build() { :; }
do_install() {
  qnx_py_install_pure || return 1
  install -Dm644 "$SRCROOT/LICENSE" "$STAGE$PREFIX/share/licenses/python3-mcap-protobuf-support/LICENSE"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
