# perl-test-requiresinternet 0.05

> Test::RequiresInternet, skips Perl tests when the network is not reachable

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://cpan.metacpan.org/authors/id/M/MA/MALLEN/Test-RequiresInternet-0.05.tar.gz |
| SHA-256 | `bba7b32a1cc0d58ce2ec20b200a7347c69631641e8cae8ff4567ad24ef1e833e` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`perl`](../perl/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_perl_testmods`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `perl-test-requiresinternet`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`perl-test-requiresinternet`](https://openqnx.github.io/oss/package/x86_64/perl-test-requiresinternet.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/perl-test-requiresinternet.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add perl-test-requiresinternet` (dependencies come along); one version: `apk add perl-test-requiresinternet=<version>` | `apk del perl-test-requiresinternet` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install perl-test-requiresinternet` (dependencies first) | `oss-get remove perl-test-requiresinternet` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-perl-testmods && /usr/local/bin/qnx-port-tests/test_perl_testmods    # its on-target test, from tests-8.0.6-<arch>-p
apk del perl-test-requiresinternet qnx-test-perl-testmods
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/perl-test-requiresinternet.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/perl-test-requiresinternet.list
rm var/lib/manual/perl-test-requiresinternet.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild perl-test-requiresinternet` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (2 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild perl
```

<details><summary>Full build chain (2)</summary>

[`libxcrypt`](../libxcrypt/) [`perl`](../perl/)
</details>

### 2. Get the upstream source

```bash
URL=https://cpan.metacpan.org/authors/id/M/MA/MALLEN/Test-RequiresInternet-0.05.tar.gz
mkdir -p dist src/perl-test-requiresinternet
curl -fL -o dist/$(basename $URL) $URL
echo "bba7b32a1cc0d58ce2ec20b200a7347c69631641e8cae8ff4567ad24ef1e833e  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/perl-test-requiresinternet --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/perl-test-requiresinternet; B=build/$QNX_ARCH/perl-test-requiresinternet; mkdir -p $B
```

```bash
do_configure() { :; }
```

```bash
do_build() { :; }
```

```bash
do_install() { qnx_perl_pure_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- perl-test-requiresinternet: Test::RequiresInternet, skips Perl tests when the network is not reachable. Pure Perl: lib/ as released into the target perl's site library (scripts/lib/perl-module.sh).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH perl-test-requiresinternet`.

### 5. What it installs

1 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/perl-test-requiresinternet` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa perl-test-requiresinternet
ls dists/8.0/*/ | grep '^perl-test-requiresinternet-'
```

This writes `perl-test-requiresinternet-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add perl-test-requiresinternet
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/perl-test-requiresinternet-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/perl-test-requiresinternet-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_perl_testmods`](../../tests/src/) links perl-test-requiresinternet the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-perl-testmods`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-perl-testmods
/usr/local/bin/qnx-port-tests/test_perl_testmods
```

```
== perl-test-requiresinternet ==
  ok   ...
PASS perl-test-requiresinternet
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_perl_testmods` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_perl_testmods`](../../tests/src/) -- a program linked against perl-test-requiresinternet the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - …: exit status …

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | perl-test-deep 1.205-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/perl-test-deep-1.205-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | perl-test-fatal 0.019-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/perl-test-fatal-0.019-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | perl-test-leaktrace 0.17-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/perl-test-leaktrace-0.17-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | perl-test-needs 0.002010-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/perl-test-needs-0.002010-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | perl-test-requires 0.11-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/perl-test-requires-0.11-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | perl-test-requiresinternet 0.05-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/perl-test-requiresinternet-0.05-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | perl-test-warnings 0.038-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/perl-test-warnings-0.038-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | perl-try-tiny 0.32-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/perl-try-tiny-0.32-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-deep 1.205-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-deep-1.205-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-fatal 0.019-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-fatal-0.019-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-leaktrace 0.17-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-leaktrace-0.17-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-needs 0.002010-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-needs-0.002010-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-requires 0.11-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-requires-0.11-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-requiresinternet 0.05-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-requiresinternet-0.05-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-warnings 0.038-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-warnings-0.038-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-try-tiny 0.32-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/perl-try-tiny-0.32-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-fatal 0.019-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-fatal-0.019-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-leaktrace 0.17-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-leaktrace-0.17-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-needs 0.002010-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-needs-0.002010-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-requires 0.11-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-requires-0.11-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-requiresinternet 0.05-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-requiresinternet-0.05-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-warnings 0.038-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-warnings-0.038-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-try-tiny 0.32-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/perl-try-tiny-0.32-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-deep 1.205-r1 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-deep-1.205-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-deep 1.205-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-deep-1.205-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-fatal 0.019-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-fatal-0.019-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-leaktrace 0.17-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-leaktrace-0.17-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-needs 0.002010-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-needs-0.002010-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-requires 0.11-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-requires-0.11-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-requiresinternet 0.05-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-requiresinternet-0.05-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-warnings 0.038-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-warnings-0.038-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-try-tiny 0.32-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/perl-try-tiny-0.32-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-deep 1.205-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-deep-1.205-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-fatal 0.019-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-fatal-0.019-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-leaktrace 0.17-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-leaktrace-0.17-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-needs 0.002010-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-needs-0.002010-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-requires 0.11-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-requires-0.11-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-requiresinternet 0.05-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-requiresinternet-0.05-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-warnings 0.038-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/perl-test-warnings-0.038-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | perl-test-deep 1.205-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/perl-test-deep-1.205-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | perl-test-fatal 0.019-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/perl-test-fatal-0.019-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | perl-test-leaktrace 0.17-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/perl-test-leaktrace-0.17-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | perl-test-needs 0.002010-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/perl-test-needs-0.002010-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | perl-test-requires 0.11-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/perl-test-requires-0.11-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | perl-test-requiresinternet 0.05-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/perl-test-requiresinternet-0.05-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | perl-test-warnings 0.038-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/perl-test-warnings-0.038-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | perl-try-tiny 0.32-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/perl-try-tiny-0.32-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-deep 1.205-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/perl-test-deep-1.205-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-fatal 0.019-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/perl-test-fatal-0.019-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-leaktrace 0.17-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/perl-test-leaktrace-0.17-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-needs 0.002010-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/perl-test-needs-0.002010-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-requires 0.11-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/perl-test-requires-0.11-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-requiresinternet 0.05-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/perl-test-requiresinternet-0.05-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-warnings 0.038-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/perl-test-warnings-0.038-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-try-tiny 0.32-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/perl-try-tiny-0.32-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-fatal 0.019-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/perl-test-fatal-0.019-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-leaktrace 0.17-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/perl-test-leaktrace-0.17-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-needs 0.002010-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/perl-test-needs-0.002010-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-requires 0.11-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/perl-test-requires-0.11-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-requiresinternet 0.05-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/perl-test-requiresinternet-0.05-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-warnings 0.038-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/perl-test-warnings-0.038-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-try-tiny 0.32-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/perl-try-tiny-0.32-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-deep 1.205-r1 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/x86_64/perl-test-deep-1.205-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-deep 1.205-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/perl-test-deep-1.205-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-fatal 0.019-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/perl-test-fatal-0.019-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-leaktrace 0.17-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/perl-test-leaktrace-0.17-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-needs 0.002010-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/perl-test-needs-0.002010-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-requires 0.11-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/perl-test-requires-0.11-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-requiresinternet 0.05-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/perl-test-requiresinternet-0.05-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-warnings 0.038-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/perl-test-warnings-0.038-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-try-tiny 0.32-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/perl-try-tiny-0.32-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-deep 1.205-r3 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/perl-test-deep-1.205-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-fatal 0.019-r3 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/perl-test-fatal-0.019-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-leaktrace 0.17-r3 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/perl-test-leaktrace-0.17-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-needs 0.002010-r3 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/perl-test-needs-0.002010-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-requires 0.11-r3 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/perl-test-requires-0.11-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-requiresinternet 0.05-r3 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/perl-test-requiresinternet-0.05-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-test-warnings 0.038-r3 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/perl-test-warnings-0.038-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.05**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add perl-test-requiresinternet=<version>`), sources in `ported/perl-test-requiresinternet/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates perl-test-requiresinternet`; port one with `scripts/port-update perl-test-requiresinternet`.

<details><summary>recipe.sh</summary>

```bash
# perl-test-requiresinternet: Test::RequiresInternet, skips Perl tests when the network is not reachable.
# Pure Perl: lib/ as released into the target perl's site library
# (scripts/lib/perl-module.sh).
VERSION=0.05
TARBALL=https://cpan.metacpan.org/authors/id/M/MA/MALLEN/Test-RequiresInternet-0.05.tar.gz
SHA256=bba7b32a1cc0d58ce2ec20b200a7347c69631641e8cae8ff4567ad24ef1e833e
DEPS="perl"
RUNTIME_DEPS="perl"
BUILDSYS=custom
source "$WS/scripts/lib/perl-module.sh"
do_configure() { :; }
do_build() { :; }
do_install() { qnx_perl_pure_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
