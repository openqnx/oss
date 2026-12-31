# ngrep 1.49.0

> grep for network traffic: shows packets whose payload matches a pattern

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/jpr5/ngrep/archive/refs/tags/v1.49.0.tar.gz |
| SHA-256 | `6c94b31681316b7469a3ace92d2aeec7c9f490bd6782453dff2ade0e289a3348` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`libpcap`](../libpcap/) [`pcre2`](../pcre2/) |
| Run-time dependencies | [`libpcap`](../libpcap/) [`pcre2`](../pcre2/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_ngrep`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `ngrep` (programs, shared libraries, run-time data) and `ngrep-dev` (headers, pkg-config/CMake files, static libraries; needs `ngrep`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`ngrep`](https://openqnx.github.io/oss/package/x86_64/ngrep.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ngrep.html)) · [`ngrep-dev`](https://openqnx.github.io/oss/package/x86_64/ngrep-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ngrep-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add ngrep` (dependencies come along); one version: `apk add ngrep=<version>` | `apk del ngrep` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install ngrep` (dependencies first) | `oss-get remove ngrep` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`ngrep-dev` the same way, by its own name (`apk add ngrep-dev`, `oss-get install ngrep-dev`, by hand with its own file and list `ngrep-dev.list`); remove it before `ngrep`, which it needs.

```sh
# on the QNX target, as root
apk add ngrep ngrep-dev
apk add qnx-test-ngrep && /usr/local/bin/qnx-port-tests/test_ngrep    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del ngrep ngrep-dev qnx-test-ngrep
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/ngrep.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/ngrep.list
rm var/lib/manual/ngrep.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild ngrep` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (4 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild libpcap pcre2
```

<details><summary>Full build chain (4)</summary>

[`bzip2`](../bzip2/) [`libpcap`](../libpcap/) [`pcre2`](../pcre2/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
URL=https://github.com/jpr5/ngrep/archive/refs/tags/v1.49.0.tar.gz
mkdir -p dist src/ngrep
curl -fL -o dist/$(basename $URL) $URL
echo "6c94b31681316b7469a3ace92d2aeec7c9f490bd6782453dff2ade0e289a3348  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/ngrep --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/ngrep < ports/ngrep/patches/0001-qnx.patch
```

**[`0001-qnx.patch`](patches/0001-qnx.patch)** — Know QNX: its name in configure, and the same system headers as on Linux.

Touches: `configure.ac`, `configure`, `ngrep.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/ngrep; B=build/$QNX_ARCH/ngrep; mkdir -p $B
```

```bash
do_build() {
  mkdir -p "$B" && cp -a "$S/." "$B/" || return 1   # its Makefile builds in the source tree only
  ( cd "$B" && CC="qcc -V$QCC_TARGET" CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include" \
    CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include $QNX_PREFIX_MAP_FLAGS" \
    LDFLAGS="-L$STAGE$PREFIX/lib -Wl,-rpath-link,$STAGE$PREFIX/lib" LIBS="-lsocket" \
    NGREP_PCRE2_CONFIG_SCRIPT="$STAGE$PREFIX/bin/pcre2-config" \
    ./configure --host="$QNX_TRIPLE" --target="$QNX_TRIPLE" --prefix="$PREFIX" \
      --enable-ipv6 --enable-pcre2 --disable-dropprivs --disable-container-resolution \
      --with-pcap-includes="$STAGE$PREFIX/include" ) || return 1
  make -C "$B" debug
}
```

```bash
do_install() {
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/share/man/man8" &&
  install -m 755 "$B/ngrep" "$STAGE$PREFIX/bin/ngrep" &&
  install -m 644 "$B/ngrep.8" "$STAGE$PREFIX/share/man/man8/ngrep.8"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- ngrep: grep for network traffic: prints the packets whose payload matches a regular expression, live from an interface or from a capture file (-I), with a BPF filter as in tcpdump. Live capture needs root.
- pcre2: this tree's, not the GNU regex copy of 1993 in the source. dropprivs: ngrep would change to the user "nobody", which a QNX image need not have, and stop without it. container-resolution: names of Docker containers, not on QNX.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH ngrep`.

### 5. What it installs

2 files under `/usr/local`, 1 programs.

```
/usr/local/bin/ngrep
```

The complete list is `stage/<arch>/.manifest/ngrep` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa ngrep
ls dists/8.0/*/ | grep '^ngrep-'
```

This writes `ngrep-<ver>-r0.tar.gz` (run time) and `ngrep-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add ngrep
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/ngrep-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/ngrep-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_ngrep`](../../tests/src/) links ngrep the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-ngrep`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-ngrep
/usr/local/bin/qnx-port-tests/test_ngrep
```

```
== ngrep ==
  ok   ...
PASS ngrep
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_ngrep` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_ngrep`](../../tests/src/) -- a program linked against ngrep the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version
   - match
   - BPF filter
   - BPF filter without a match
   - no match
   - wrong pattern refused
   - -O writes the packet unchanged

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ngrep 1.49.0-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/ngrep-1.49.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ngrep 1.49.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/ngrep-1.49.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.49.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add ngrep=<version>`), sources in `ported/ngrep/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates ngrep`; port one with `scripts/port-update ngrep`.

<details><summary>recipe.sh</summary>

```bash
# ngrep: grep for network traffic: prints the packets whose payload matches a
# regular expression, live from an interface or from a capture file (-I), with
# a BPF filter as in tcpdump. Live capture needs root.
VERSION=1.49.0
TARBALL=https://github.com/jpr5/ngrep/archive/refs/tags/v1.49.0.tar.gz
SHA256=6c94b31681316b7469a3ace92d2aeec7c9f490bd6782453dff2ade0e289a3348
DEPS="libpcap pcre2"
BUILDSYS=custom
# pcre2: this tree's, not the GNU regex copy of 1993 in the source.
# dropprivs: ngrep would change to the user "nobody", which a QNX image need
# not have, and stop without it. container-resolution: names of Docker
# containers, not on QNX.
do_build() {
  mkdir -p "$B" && cp -a "$S/." "$B/" || return 1   # its Makefile builds in the source tree only
  ( cd "$B" && CC="qcc -V$QCC_TARGET" CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include" \
    CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include $QNX_PREFIX_MAP_FLAGS" \
    LDFLAGS="-L$STAGE$PREFIX/lib -Wl,-rpath-link,$STAGE$PREFIX/lib" LIBS="-lsocket" \
    NGREP_PCRE2_CONFIG_SCRIPT="$STAGE$PREFIX/bin/pcre2-config" \
    ./configure --host="$QNX_TRIPLE" --target="$QNX_TRIPLE" --prefix="$PREFIX" \
      --enable-ipv6 --enable-pcre2 --disable-dropprivs --disable-container-resolution \
      --with-pcap-includes="$STAGE$PREFIX/include" ) || return 1
  make -C "$B" debug
}
do_install() {
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/share/man/man8" &&
  install -m 755 "$B/ngrep" "$STAGE$PREFIX/bin/ngrep" &&
  install -m 644 "$B/ngrep.8" "$STAGE$PREFIX/share/man/man8/ngrep.8"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
