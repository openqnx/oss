# sscep 0.10.0

> Simple SCEP client for certificate enrollment

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/certnanny/sscep.git (tag `v0.10.0`) |
| Build system | CMake |
| QNX patches | 1 |
| Build dependencies | [`openssl`](../openssl/) |
| Run-time dependencies | [`openssl`](../openssl/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_sscep`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `sscep`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`sscep`](https://openqnx.github.io/oss/package/x86_64/sscep.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sscep.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add sscep` (dependencies come along); one version: `apk add sscep=<version>` | `apk del sscep` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install sscep` (dependencies first) | `oss-get remove sscep` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-sscep && /usr/local/bin/qnx-port-tests/test_sscep    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del sscep qnx-test-sscep
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/sscep.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/sscep.list
rm var/lib/manual/sscep.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild sscep` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (1 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild openssl
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v0.10.0 --recurse-submodules --shallow-submodules \
    https://github.com/certnanny/sscep.git src/sscep
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/sscep < ports/sscep/patches/0001-openssl-4-asn1-string-accessors.patch
```

**[`0001-openssl-4-asn1-string-accessors.patch`](patches/0001-openssl-4-asn1-string-accessors.patch)** — fileutils: read the key usage bits through ASN1_STRING accessors

> OpenSSL 4.0 made ASN1_STRING opaque, so usage->length and usage->data on
> the keyUsage ASN1_BIT_STRING fail to compile ("invalid use of incomplete
> typedef 'ASN1_BIT_STRING'"). Use ASN1_STRING_length() and
> ASN1_STRING_get0_data(), which exist since OpenSSL 1.1.0.
>
> ---

Touches: `src/fileutils.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/sscep -B build/$QNX_ARCH/sscep -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF
cmake --build build/$QNX_ARCH/sscep -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/sscep
```

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH sscep`.

### 5. What it installs

1 files under `/usr/local`, 1 programs.

```
/usr/local/bin/sscep
```

The complete list is `stage/<arch>/.manifest/sscep` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa sscep
ls dists/8.0/*/ | grep '^sscep-'
```

This writes `sscep-<ver>-r0.tar.gz` (run time) and `sscep-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add sscep
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/sscep-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/sscep-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_sscep`](../../tests/src/) links sscep the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-sscep`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-sscep
/usr/local/bin/qnx-port-tests/test_sscep
```

```
== sscep ==
  ok   ...
PASS sscep
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_sscep` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_sscep`](../../tests/src/) -- a program linked against sscep the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - usage: $(echo
   - test CA made with $(
   - sscep sent GetCACaps, then GetCACert
   - fingerprint matches openssl: …:...
   - CA written as PEM: …
   - no server: fails cleanly (rc=…)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | sscep 0.10.0-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/sscep-0.10.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | sscep 0.10.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/sscep-0.10.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sscep 0.10.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/sscep-0.10.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sscep 0.10.0-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/sscep-0.10.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sscep 0.10.0-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/sscep-0.10.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | sscep 0.10.0-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/sscep-0.10.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | sscep 0.10.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/sscep-0.10.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sscep 0.10.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/sscep-0.10.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sscep 0.10.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/sscep-0.10.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sscep 0.10.0-r2 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/sscep-0.10.0-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.10.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add sscep=<version>`), sources in `ported/sscep/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates sscep`; port one with `scripts/port-update sscep`.

<details><summary>recipe.sh</summary>

```bash
VERSION=0.10.0; GIT=https://github.com/certnanny/sscep.git; REF=v0.10.0
DEPS="openssl"
CMAKE_ARGS_EXTRA=( )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
