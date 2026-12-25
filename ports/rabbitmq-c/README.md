# rabbitmq-c 0.18.2

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/alanxz/rabbitmq-c.git (tag `v0.18.2`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | [`openssl`](../openssl/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_rabbitmq_c`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `rabbitmq-c` (programs, shared libraries, run-time data) and `rabbitmq-c-dev` (headers, pkg-config/CMake files, static libraries; needs `rabbitmq-c`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`rabbitmq-c`](https://openqnx.github.io/oss/package/x86_64/rabbitmq-c.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/rabbitmq-c.html)) · [`rabbitmq-c-dev`](https://openqnx.github.io/oss/package/x86_64/rabbitmq-c-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/rabbitmq-c-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add rabbitmq-c` (dependencies come along); one version: `apk add rabbitmq-c=<version>` | `apk del rabbitmq-c` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install rabbitmq-c` (dependencies first) | `oss-get remove rabbitmq-c` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`rabbitmq-c-dev` the same way, by its own name (`apk add rabbitmq-c-dev`, `oss-get install rabbitmq-c-dev`, by hand with its own file and list `rabbitmq-c-dev.list`); remove it before `rabbitmq-c`, which it needs.

```sh
# on the QNX target, as root
apk add rabbitmq-c rabbitmq-c-dev
apk add qnx-test-rabbitmq-c && /usr/local/bin/qnx-port-tests/test_rabbitmq_c    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del rabbitmq-c rabbitmq-c-dev qnx-test-rabbitmq-c
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/rabbitmq-c.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/rabbitmq-c.list
rm var/lib/manual/rabbitmq-c.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild rabbitmq-c` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v0.18.2 --recurse-submodules --shallow-submodules \
    https://github.com/alanxz/rabbitmq-c.git src/rabbitmq-c
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/rabbitmq-c -B build/$QNX_ARCH/rabbitmq-c -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_TESTING=OFF
cmake --build build/$QNX_ARCH/rabbitmq-c -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/rabbitmq-c
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- rabbitmq-c: <what it is, in one line>. Ported by request; see ports/rabbitmq-c/README.md. <why it is built the way it is: options, what is left out and why>

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH rabbitmq-c`.

### 5. What it installs

18 files under `/usr/local`: 3 shared-library entries, 9 headers.

```
/usr/local/lib/librabbitmq.so
/usr/local/lib/librabbitmq.so.0.18.2
/usr/local/lib/librabbitmq.so.4
```

The complete list is `stage/<arch>/.manifest/rabbitmq-c` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa rabbitmq-c
ls dists/8.0/*/ | grep '^rabbitmq-c-'
```

This writes `rabbitmq-c-<ver>-r0.tar.gz` (run time) and `rabbitmq-c-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add rabbitmq-c
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/rabbitmq-c-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/rabbitmq-c-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_rabbitmq_c`](../../tests/src/) links rabbitmq-c the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-rabbitmq-c`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-rabbitmq-c
/usr/local/bin/qnx-port-tests/test_rabbitmq_c
```

```
== rabbitmq-c ==
  ok   ...
PASS rabbitmq-c
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_rabbitmq_c` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_rabbitmq_c`](../../tests/src/) -- a program linked against rabbitmq-c the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - a full URL is parsed
   - user, password, host, port and vhost are its parts
   - amqps:// takes port 5671 and the default user
   - a URL that is not amqp:// is refused
   - a TCP socket object is created
   - opening a closed port fails

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rabbitmq-c 0.18.1-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/rabbitmq-c-0.18.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rabbitmq-c 0.18.1-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/rabbitmq-c-0.18.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rabbitmq-c 0.18.2-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/rabbitmq-c-0.18.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rabbitmq-c 0.18.1-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/rabbitmq-c-0.18.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rabbitmq-c 0.18.1-r1 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/rabbitmq-c-0.18.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rabbitmq-c 0.18.2-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/rabbitmq-c-0.18.2-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.18.2**. Kept from earlier: `0.18.1` ([recipe and patches](versions/0.18.1/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add rabbitmq-c=<version>`), sources in `ported/rabbitmq-c/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates rabbitmq-c`; port one with `scripts/port-update rabbitmq-c`.

<details><summary>recipe.sh</summary>

```bash
# rabbitmq-c: <what it is, in one line>. Ported by request; see ports/rabbitmq-c/README.md.
# <why it is built the way it is: options, what is left out and why>
VERSION=0.18.2; GIT=https://github.com/alanxz/rabbitmq-c.git; REF=v0.18.2
DEPS=""            # components it needs first (ports/<name>), space separated
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
