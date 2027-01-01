# sshpass 1.10

> Noninteractive ssh password auth

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://downloads.sourceforge.net/project/sshpass/sshpass/1.10/sshpass-1.10.tar.gz |
| SHA-256 | `ad1106c203cbb56185ca3bad8c6ccafca3b4064696194da879f81c8d7bdfeeda` |
| Build system | GNU Autotools |
| QNX patches | 2 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_sshpass`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `sshpass` (programs, shared libraries, run-time data) and `sshpass-dev` (headers, pkg-config/CMake files, static libraries; needs `sshpass`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`sshpass`](https://openqnx.github.io/oss/package/x86_64/sshpass.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sshpass.html)) · [`sshpass-dev`](https://openqnx.github.io/oss/package/x86_64/sshpass-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sshpass-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add sshpass` (dependencies come along); one version: `apk add sshpass=<version>` | `apk del sshpass` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install sshpass` (dependencies first) | `oss-get remove sshpass` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`sshpass-dev` the same way, by its own name (`apk add sshpass-dev`, `oss-get install sshpass-dev`, by hand with its own file and list `sshpass-dev.list`); remove it before `sshpass`, which it needs.

```sh
# on the QNX target, as root
apk add sshpass sshpass-dev
apk add qnx-test-sshpass && /usr/local/bin/qnx-port-tests/test_sshpass    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del sshpass sshpass-dev qnx-test-sshpass
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/sshpass.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/sshpass.list
rm var/lib/manual/sshpass.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild sshpass` performs exactly the same steps (2–5) in one command.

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
URL=https://downloads.sourceforge.net/project/sshpass/sshpass/1.10/sshpass-1.10.tar.gz
mkdir -p dist src/sshpass
curl -fL -o dist/$(basename $URL) $URL
echo "ad1106c203cbb56185ca3bad8c6ccafca3b4064696194da879f81c8d7bdfeeda  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/sshpass --strip-components=1
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/sshpass < ports/sshpass/patches/0001-getopt-optional-e-argument.patch
patch -p1 -d src/sshpass < ports/sshpass/patches/0002-env-unset-no-crash.patch
```

**[`0001-getopt-optional-e-argument.patch`](patches/0001-getopt-optional-e-argument.patch)** — -e: do not take the next word as the variable name with a POSIX getopt.

> sshpass declares -e with an optional argument ("e::", the name of the
> environment variable, SSHPASS by default). Optional arguments are a GNU
> getopt extension; QNX's POSIX getopt treats "e::" as a required argument, so
> "sshpass -e ssh host" read the variable name from "ssh" and failed ('-e
> option given but "ssh" environment variable is not set'). When getopt hands
> -e a separate word, give it back: GNU getopt never does that for an
> optional argument, so the behaviour there is unchanged, and "-eNAME" still
> names the variable everywhere.

Touches: `main.c` · Upstream status: QNX-specific

**[`0002-env-unset-no-crash.patch`](patches/0002-env-unset-no-crash.patch)** — -e with an unset variable: report it, do not crash.

> When the variable -e names is not set, sshpass reports it and then still
> calls hide_password(), which copies args.orig_password -- NULL here -- and
> dies with SIGSEGV instead of exiting with its "invalid arguments" status.
> Only hide a password that exists.

Touches: `main.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/sshpass && cd build/$QNX_ARCH/sshpass
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
ac_cv_func_malloc_0_nonnull=yes \
$OLDPWD/src/sshpass/configure --host=$QNX_TRIPLE --prefix=/usr/local
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- sshpass: runs ssh (or any program that asks for a password on its terminal) with the password given on the command line, a file, a descriptor or the environment: it starts the program on a pseudo-terminal of its own and answers the prompt.
- AC_FUNC_MALLOC cannot run its test when cross-compiling and assumes malloc(0) returns NULL, then calls an rpl_malloc() nothing provides. QNX's malloc(0) returns a unique pointer (glibc behaviour).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH sshpass`.

### 5. What it installs

2 files under `/usr/local`, 1 programs.

```
/usr/local/bin/sshpass
```

The complete list is `stage/<arch>/.manifest/sshpass` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa sshpass
ls dists/8.0/*/ | grep '^sshpass-'
```

This writes `sshpass-<ver>-r0.tar.gz` (run time) and `sshpass-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add sshpass
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/sshpass-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/sshpass-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_sshpass`](../../tests/src/) links sshpass the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-sshpass`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-sshpass
/usr/local/bin/qnx-port-tests/test_sshpass
```

```
== sshpass ==
  ok   ...
PASS sshpass
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_sshpass` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_sshpass`](../../tests/src/) -- a program linked against sshpass the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - sshpass -V: …
   - -p: password answered on the pty, accepted
   - -f: password from a file
   - -e: password from SSHPASS
   - -d 3: password from a descriptor
   - wrong password: prompted again, sshpass exits 5
   - -P PIN: a custom prompt matched
   - unknown host key question: sshpass exits 6
   - the program's exit status (3) is passed through
   - two password sources: exit 2 (conflicting arguments)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | sshpass 1.10-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/sshpass-1.10-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sshpass 1.10-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/sshpass-1.10-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sshpass 1.10-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/sshpass-1.10-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sshpass 1.10-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/sshpass-1.10-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sshpass 1.10-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/sshpass-1.10-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | sshpass 1.10-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/sshpass-1.10-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sshpass 1.10-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/sshpass-1.10-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sshpass 1.10-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/sshpass-1.10-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sshpass 1.10-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/sshpass-1.10-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sshpass 1.10-r3 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/sshpass-1.10-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.10**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add sshpass=<version>`), sources in `ported/sshpass/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates sshpass`; port one with `scripts/port-update sshpass`.

<details><summary>recipe.sh</summary>

```bash
# sshpass: runs ssh (or any program that asks for a password on its terminal)
# with the password given on the command line, a file, a descriptor or the
# environment: it starts the program on a pseudo-terminal of its own and
# answers the prompt.
VERSION=1.10
TARBALL=https://downloads.sourceforge.net/project/sshpass/sshpass/1.10/sshpass-1.10.tar.gz
SHA256=ad1106c203cbb56185ca3bad8c6ccafca3b4064696194da879f81c8d7bdfeeda
BUILDSYS=autotools
# AC_FUNC_MALLOC cannot run its test when cross-compiling and assumes
# malloc(0) returns NULL, then calls an rpl_malloc() nothing provides. QNX's
# malloc(0) returns a unique pointer (glibc behaviour).
CONF_ENV=( ac_cv_func_malloc_0_nonnull=yes )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
