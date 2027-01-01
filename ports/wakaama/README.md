# wakaama 20260526

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/eclipse-wakaama/wakaama.git (tag `snapshots/2026-05-26`) |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_wakaama`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `wakaama` (programs, shared libraries, run-time data) and `wakaama-dev` (headers, pkg-config/CMake files, static libraries; needs `wakaama`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`wakaama`](https://openqnx.github.io/oss/package/x86_64/wakaama.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/wakaama.html)) · [`wakaama-dev`](https://openqnx.github.io/oss/package/x86_64/wakaama-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/wakaama-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add wakaama` (dependencies come along); one version: `apk add wakaama=<version>` | `apk del wakaama` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install wakaama` (dependencies first) | `oss-get remove wakaama` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`wakaama-dev` the same way, by its own name (`apk add wakaama-dev`, `oss-get install wakaama-dev`, by hand with its own file and list `wakaama-dev.list`); remove it before `wakaama`, which it needs.

```sh
# on the QNX target, as root
apk add wakaama wakaama-dev
apk add qnx-test-wakaama && /usr/local/bin/qnx-port-tests/test_wakaama    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del wakaama wakaama-dev qnx-test-wakaama
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/wakaama.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/wakaama.list
rm var/lib/manual/wakaama.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild wakaama` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b snapshots/2026-05-26 --recurse-submodules --shallow-submodules \
    https://github.com/eclipse-wakaama/wakaama.git src/wakaama
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/wakaama < ports/wakaama/patches/0001-qnx-tinydtls-random-from-dev-urandom.patch
```

**[`0001-qnx-tinydtls-random-from-dev-urandom.patch`](patches/0001-qnx-tinydtls-random-from-dev-urandom.patch)** — tinydtls on QNX: random bytes from /dev/urandom

> tinydtls: the check for getrandom() succeeds in the QNX build, but QNX has no
> <sys/random.h> ("sys/random.h: No such file or directory"). On QNX the bytes are
> read from /dev/urandom for every request; the other fallback (rand() seeded once)
> is not used for DTLS keys.

Touches: `transport/tinydtls/third_party/tinydtls/platform-specific/dtls_prng_posix.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/wakaama; B=build/$QNX_ARCH/wakaama; mkdir -p $B
```

```bash
do_configure() {
  local e
  for e in $WAKAAMA_PROGRAMS; do
    cmake -S "$S/examples/${e%%:*}" -B "$B/${e##*:}" -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF -DWAKAAMA_UNIT_TESTS=OFF || return 1
  done
}
```

```bash
do_build() {
  local e
  for e in $WAKAAMA_PROGRAMS; do cmake --build "$B/${e##*:}" -j"$(nproc)" || return 1; done
}
```

```bash
do_install() {
  local e
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/include/wakaama" "$STAGE$PREFIX/share/doc/wakaama"
  for e in $WAKAAMA_PROGRAMS; do
    install -m755 "$B/${e##*:}/${e##*:}" "$STAGE$PREFIX/bin/${e##*:}" || return 1
  done
  install -m644 "$S/include/liblwm2m.h" "$STAGE$PREFIX/include/wakaama/"
  install -m644 "$S/README.md" "$STAGE$PREFIX/share/doc/wakaama/"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- wakaama: Eclipse Wakaama, an OMA Lightweight M2M (LwM2M) implementation in C -- CoAP, the LwM2M object model, client, server and bootstrap-server roles. Wakaama is meant to be compiled into an application (its options are chosen per program, and it has no install step), so what is installed here are upstream's example programs, each built with the library configuration it asks for: lwm2mclient            LwM2M client over UDP lwm2mclient_tinydtls   the same over DTLS (tinydtls, carried by Wakaama) lwm2mserver            LwM2M server bootstrap_server       LwM2M bootstrap server plus the public header (include/wakaama/liblwm2m.h) and the sources' place for a program that embeds it: share/doc/wakaama/README.md. Upstream makes no releases any more, only dated snapshot tags: the version is the date of the tag. The unit tests (CUnit) are not built.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH wakaama`.

### 5. What it installs

6 files under `/usr/local`, 4 programs, 1 headers.

```
/usr/local/bin/bootstrap_server
/usr/local/bin/lwm2mclient
/usr/local/bin/lwm2mclient_tinydtls
/usr/local/bin/lwm2mserver
```

The complete list is `stage/<arch>/.manifest/wakaama` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa wakaama
ls dists/8.0/*/ | grep '^wakaama-'
```

This writes `wakaama-<ver>-r0.tar.gz` (run time) and `wakaama-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add wakaama
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/wakaama-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/wakaama-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_wakaama`](../../tests/src/) links wakaama the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-wakaama`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-wakaama
/usr/local/bin/qnx-port-tests/test_wakaama
```

```
== wakaama ==
  ok   ...
PASS wakaama
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_wakaama` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_wakaama`](../../tests/src/) -- a program linked against wakaama the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - … is installed
   - the client registers with the server
   - the server lists the client's objects
   - replace with a real check

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wakaama 20260526-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/wakaama-20260526-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wakaama 20260526-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/wakaama-20260526-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wakaama 20260526-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/wakaama-20260526-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wakaama 20260526-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/wakaama-20260526-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **20260526**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add wakaama=<version>`), sources in `ported/wakaama/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates wakaama`; port one with `scripts/port-update wakaama`.

<details><summary>recipe.sh</summary>

```bash
# wakaama: Eclipse Wakaama, an OMA Lightweight M2M (LwM2M) implementation in C -- CoAP,
# the LwM2M object model, client, server and bootstrap-server roles.
# Wakaama is meant to be compiled into an application (its options are chosen per
# program, and it has no install step), so what is installed here are upstream's
# example programs, each built with the library configuration it asks for:
#   lwm2mclient            LwM2M client over UDP
#   lwm2mclient_tinydtls   the same over DTLS (tinydtls, carried by Wakaama)
#   lwm2mserver            LwM2M server
#   bootstrap_server       LwM2M bootstrap server
# plus the public header (include/wakaama/liblwm2m.h) and the sources' place for a
# program that embeds it: share/doc/wakaama/README.md.
# Upstream makes no releases any more, only dated snapshot tags: the version is the
# date of the tag. The unit tests (CUnit) are not built.
VERSION=20260526; GIT=https://github.com/eclipse-wakaama/wakaama.git; REF=snapshots/2026-05-26
DEPS=""
BUILDSYS=custom
WAKAAMA_PROGRAMS="client/udp:lwm2mclient client/tinydtls:lwm2mclient_tinydtls server:lwm2mserver bootstrap_server:bootstrap_server"
do_configure() {
  local e
  for e in $WAKAAMA_PROGRAMS; do
    cmake -S "$S/examples/${e%%:*}" -B "$B/${e##*:}" -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF -DWAKAAMA_UNIT_TESTS=OFF || return 1
  done
}
do_build() {
  local e
  for e in $WAKAAMA_PROGRAMS; do cmake --build "$B/${e##*:}" -j"$(nproc)" || return 1; done
}
do_install() {
  local e
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/include/wakaama" "$STAGE$PREFIX/share/doc/wakaama"
  for e in $WAKAAMA_PROGRAMS; do
    install -m755 "$B/${e##*:}/${e##*:}" "$STAGE$PREFIX/bin/${e##*:}" || return 1
  done
  install -m644 "$S/include/liblwm2m.h" "$STAGE$PREFIX/include/wakaama/"
  install -m644 "$S/README.md" "$STAGE$PREFIX/share/doc/wakaama/"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
