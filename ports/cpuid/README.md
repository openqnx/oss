# cpuid 20260503

> Detailed information about x86 CPUs from the CPUID instruction

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | http://www.etallen.com/cpuid/cpuid-20260503.src.tar.gz |
| SHA-256 | `8ee10fb48d4aa20c484a75d6852883710286ed2975c314bda6d0b0383908cbfe` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_cpuid`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `cpuid` (programs, shared libraries, run-time data) and `cpuid-dev` (headers, pkg-config/CMake files, static libraries; needs `cpuid`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`cpuid`](https://openqnx.github.io/oss/package/x86_64/cpuid.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/cpuid.html)) · [`cpuid-dev`](https://openqnx.github.io/oss/package/x86_64/cpuid-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/cpuid-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add cpuid` (dependencies come along); one version: `apk add cpuid=<version>` | `apk del cpuid` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install cpuid` (dependencies first) | `oss-get remove cpuid` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`cpuid-dev` the same way, by its own name (`apk add cpuid-dev`, `oss-get install cpuid-dev`, by hand with its own file and list `cpuid-dev.list`); remove it before `cpuid`, which it needs.

```sh
# on the QNX target, as root
apk add cpuid cpuid-dev
apk add qnx-test-cpuid && /usr/local/bin/qnx-port-tests/test_cpuid    # its on-target test, from tests-8.0.6-<arch>
apk del cpuid cpuid-dev qnx-test-cpuid
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/cpuid.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/cpuid.list
rm var/lib/manual/cpuid.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild cpuid` performs exactly the same steps (2–5) in one command.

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
URL=http://www.etallen.com/cpuid/cpuid-20260503.src.tar.gz
mkdir -p dist src/cpuid
curl -fL -o dist/$(basename $URL) $URL
echo "8ee10fb48d4aa20c484a75d6852883710286ed2975c314bda6d0b0383908cbfe  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/cpuid --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/cpuid < ports/cpuid/patches/0001-qnx-runmask.patch
```

**[`0001-qnx-runmask.patch`](patches/0001-qnx-runmask.patch)** — Bind to each CPU with QNX's run mask

> cpuid reads every logical CPU by moving itself there first. QNX has none of
> the affinity calls the program knows (sched_setaffinity(), cpuset_t); a
> thread's CPU is chosen with ThreadCtl(_NTO_TCTL_RUNMASK), and the number of
> CPUs is in the system page. A CPU number past the last one gives EINVAL, which
> is how the caller's loop over the CPUs ends.

Touches: `cpuid.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/cpuid; B=build/$QNX_ARCH/cpuid; mkdir -p $B
```

```bash
do_build() {
  mkdir -p "$B" && cd "$S" && \
  "$QNX_HOST/usr/bin/qcc" -V"$QCC_TARGET" -D_QNX_SOURCE -O2 -Wall $QNX_PREFIX_MAP_FLAGS -D_FILE_OFFSET_BITS=64 \
    -DVERSION="$VERSION" -o "$B/cpuid" cpuid.c -lregex
}
```

```bash
do_install() {
  install -Dm755 "$B/cpuid" "$STAGE$PREFIX/bin/cpuid" && \
  install -Dm644 "$S/cpuid.man" "$STAGE$PREFIX/share/man/man1/cpuid.1"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- cpuid: everything the CPUID instruction says about each CPU, decoded: model and process, features, caches, TLBs, topology, frequencies. "cpuid -1" for one CPU, "cpuid -r" for the raw values.
- cpuinfo2cpuid, which reads a Linux /proc/cpuinfo, is not installed.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH cpuid`.

### 5. What it installs

2 files under `/usr/local`, 1 programs.

```
/usr/local/bin/cpuid
```

The complete list is `stage/<arch>/.manifest/cpuid` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa cpuid
ls dists/8.0/*/ | grep '^cpuid-'
```

This writes `cpuid-<ver>-r0.tar.gz` (run time) and `cpuid-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add cpuid
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/cpuid-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/cpuid-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_cpuid`](../../tests/src/) links cpuid the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-cpuid`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-cpuid
/usr/local/bin/qnx-port-tests/test_cpuid
```

```
== cpuid ==
  ok   ...
PASS cpuid
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_cpuid` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_cpuid`](../../tests/src/) -- a program linked against cpuid the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version
   - one block per processor
   - decoded vendor = registers
   - -1: one processor
   - SSE2 reported, as on every x86_64

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cpuid 20260503-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/cpuid-20260503-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cpuid 20260503-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/cpuid-20260503-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **20260503**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add cpuid=<version>`), sources in `ported/cpuid/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates cpuid`; port one with `scripts/port-update cpuid`.

<details><summary>recipe.sh</summary>

```bash
# cpuid: everything the CPUID instruction says about each CPU, decoded:
# model and process, features, caches, TLBs, topology, frequencies.
# "cpuid -1" for one CPU, "cpuid -r" for the raw values.
VERSION=20260503
TARBALL=http://www.etallen.com/cpuid/cpuid-20260503.src.tar.gz
SHA256=8ee10fb48d4aa20c484a75d6852883710286ed2975c314bda6d0b0383908cbfe
ARCHES_SUPPORTED="x86_64"   # an x86 instruction
BUILDSYS=custom
do_build() {
  mkdir -p "$B" && cd "$S" && \
  "$QNX_HOST/usr/bin/qcc" -V"$QCC_TARGET" -D_QNX_SOURCE -O2 -Wall $QNX_PREFIX_MAP_FLAGS -D_FILE_OFFSET_BITS=64 \
    -DVERSION="$VERSION" -o "$B/cpuid" cpuid.c -lregex
}
# cpuinfo2cpuid, which reads a Linux /proc/cpuinfo, is not installed.
do_install() {
  install -Dm755 "$B/cpuid" "$STAGE$PREFIX/bin/cpuid" && \
  install -Dm644 "$S/cpuid.man" "$STAGE$PREFIX/share/man/man1/cpuid.1"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
