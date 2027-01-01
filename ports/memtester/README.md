# memtester 4.7.1

> Userspace memory tester: finds faulty RAM

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://pyropus.ca/software/memtester/old-versions/memtester-4.7.1.tar.gz |
| SHA-256 | `e427de663f7bd22d1ebee8af12506a852c010bd4fcbca1e0e6b02972d298b5bb` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_memtester`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `memtester` (programs, shared libraries, run-time data) and `memtester-dev` (headers, pkg-config/CMake files, static libraries; needs `memtester`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`memtester`](https://openqnx.github.io/oss/package/x86_64/memtester.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/memtester.html)) · [`memtester-dev`](https://openqnx.github.io/oss/package/x86_64/memtester-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/memtester-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add memtester` (dependencies come along); one version: `apk add memtester=<version>` | `apk del memtester` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install memtester` (dependencies first) | `oss-get remove memtester` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`memtester-dev` the same way, by its own name (`apk add memtester-dev`, `oss-get install memtester-dev`, by hand with its own file and list `memtester-dev.list`); remove it before `memtester`, which it needs.

```sh
# on the QNX target, as root
apk add memtester memtester-dev
apk add qnx-test-memtester && /usr/local/bin/qnx-port-tests/test_memtester    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del memtester memtester-dev qnx-test-memtester
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/memtester.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/memtester.list
rm var/lib/manual/memtester.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild memtester` performs exactly the same steps (2–5) in one command.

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
URL=https://pyropus.ca/software/memtester/old-versions/memtester-4.7.1.tar.gz
mkdir -p dist src/memtester
curl -fL -o dist/$(basename $URL) $URL
echo "e427de663f7bd22d1ebee8af12506a852c010bd4fcbca1e0e6b02972d298b5bb  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/memtester --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/memtester; B=build/$QNX_ARCH/memtester; mkdir -p $B
```

```bash
do_build() {
  mkdir -p "$B" && cd "$S" && \
  "$QNX_HOST/usr/bin/qcc" -V"$QCC_TARGET" -D_QNX_SOURCE -O2 -Wall -Wno-parentheses $QNX_PREFIX_MAP_FLAGS \
    -DPOSIX -D_FILE_OFFSET_BITS=64 -DTEST_NARROW_WRITES -o "$B/memtester" memtester.c tests.c
}
```

```bash
do_install() {
  install -Dm755 "$B/memtester" "$STAGE$PREFIX/bin/memtester" && \
  install -Dm644 "$S/memtester.8" "$STAGE$PREFIX/share/man/man8/memtester.8"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- memtester: allocates memory, locks it and runs pattern tests over it to find faulty RAM. "memtester 100M 1" tests 100 MiB once. Locking needs root; without it the test goes on with unlocked memory and says so.
- The two sources are compiled directly: upstream's makefile first builds and runs a program that prints the type of the machine, which a cross build cannot do. The definitions are those of upstream's conf-cc, less _POSIX_C_SOURCE, which only narrows what QNX's headers declare.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH memtester`.

### 5. What it installs

2 files under `/usr/local`, 1 programs.

```
/usr/local/bin/memtester
```

The complete list is `stage/<arch>/.manifest/memtester` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa memtester
ls dists/8.0/*/ | grep '^memtester-'
```

This writes `memtester-<ver>-r0.tar.gz` (run time) and `memtester-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add memtester
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/memtester-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/memtester-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_memtester`](../../tests/src/) links memtester the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-memtester`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-memtester
/usr/local/bin/qnx-port-tests/test_memtester
```

```
== memtester ==
  ok   ...
PASS memtester
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_memtester` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_memtester`](../../tests/src/) -- a program linked against memtester the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - 2M, 1 loop: exit status 0
   - all patterns done
   - no failure
   - 2 MiB obtained
   - 512K
   - no argument: refused
   - wrong suffix: refused

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | memtester 4.7.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/memtester-4.7.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | memtester 4.7.1-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/memtester-4.7.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | memtester 4.7.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/memtester-4.7.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | memtester 4.7.1-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/memtester-4.7.1-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.7.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add memtester=<version>`), sources in `ported/memtester/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates memtester`; port one with `scripts/port-update memtester`.

<details><summary>recipe.sh</summary>

```bash
# memtester: allocates memory, locks it and runs pattern tests over it to
# find faulty RAM. "memtester 100M 1" tests 100 MiB once. Locking needs root;
# without it the test goes on with unlocked memory and says so.
VERSION=4.7.1
TARBALL=https://pyropus.ca/software/memtester/old-versions/memtester-4.7.1.tar.gz
SHA256=e427de663f7bd22d1ebee8af12506a852c010bd4fcbca1e0e6b02972d298b5bb
BUILDSYS=custom
# The two sources are compiled directly: upstream's makefile first builds and
# runs a program that prints the type of the machine, which a cross build
# cannot do. The definitions are those of upstream's conf-cc, less
# _POSIX_C_SOURCE, which only narrows what QNX's headers declare.
do_build() {
  mkdir -p "$B" && cd "$S" && \
  "$QNX_HOST/usr/bin/qcc" -V"$QCC_TARGET" -D_QNX_SOURCE -O2 -Wall -Wno-parentheses $QNX_PREFIX_MAP_FLAGS \
    -DPOSIX -D_FILE_OFFSET_BITS=64 -DTEST_NARROW_WRITES -o "$B/memtester" memtester.c tests.c
}
do_install() {
  install -Dm755 "$B/memtester" "$STAGE$PREFIX/bin/memtester" && \
  install -Dm644 "$S/memtester.8" "$STAGE$PREFIX/share/man/man8/memtester.8"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
