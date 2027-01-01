# bash 5.3.9

> GNU Bourne Again shell

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://ftp.gnu.org/gnu/bash/bash-5.3.tar.gz |
| SHA-256 | `0d5cd86965f869a26cf64f4b71be7b96f90a3ba8b3d74e27e8e9d9d5550f31ba` |
| Build system | GNU Autotools |
| QNX patches | 2 |
| Build dependencies | [`ncurses`](../ncurses/) [`readline`](../readline/) [`libiconv`](../libiconv/) |
| Run-time dependencies | [`libiconv`](../libiconv/) [`ncurses`](../ncurses/) [`readline`](../readline/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_bash`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `bash` (programs, shared libraries, run-time data) and `bash-dev` (headers, pkg-config/CMake files, static libraries; needs `bash`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`bash`](https://openqnx.github.io/oss/package/x86_64/bash.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/bash.html)) · [`bash-dev`](https://openqnx.github.io/oss/package/x86_64/bash-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/bash-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add bash` (dependencies come along); one version: `apk add bash=<version>` | `apk del bash` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install bash` (dependencies first) | `oss-get remove bash` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`bash-dev` the same way, by its own name (`apk add bash-dev`, `oss-get install bash-dev`, by hand with its own file and list `bash-dev.list`); remove it before `bash`, which it needs.

```sh
# on the QNX target, as root
apk add bash bash-dev
apk add qnx-test-bash && /usr/local/bin/qnx-port-tests/test_bash    # its on-target test, from tests-8.0.6-<arch>
apk del bash bash-dev qnx-test-bash
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/bash.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/bash.list
rm var/lib/manual/bash.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild bash` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (3 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild ncurses readline libiconv
```

### 2. Get the upstream source

```bash
URL=https://ftp.gnu.org/gnu/bash/bash-5.3.tar.gz
mkdir -p dist src/bash
curl -fL -o dist/$(basename $URL) $URL
echo "0d5cd86965f869a26cf64f4b71be7b96f90a3ba8b3d74e27e8e9d9d5550f31ba  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/bash --strip-components=1
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/bash < ports/bash/patches/0000-gnu-official-patches.patch
patch -p1 -d src/bash < ports/bash/patches/0001-qnx8-drop-qnx4-watcom-flags.patch
```

**[`0000-gnu-official-patches.patch`](patches/0000-gnu-official-patches.patch)** — GNU's official patches bash53-001 to bash53-009 (https://ftp.gnu.org/gnu/bash/bash-5.3-patches/), applied in order; patchlevel.h is now 9.

Touches: `builtins/evalfile.c`, `jobs.c`, `lib/glob/smatch.c`, `lib/readline/input.c`, `lib/readline/isearch.c`, `lib/sh/anonfile.c` … · Upstream status: Backport

**[`0001-qnx8-drop-qnx4-watcom-flags.patch`](patches/0001-qnx8-drop-qnx4-watcom-flags.patch)** — Do not apply the QNX 4 (Watcom) compiler flags to QNX Neutrino.

> bash's configure matches every *qnx* host and adds "-Dqnx -F -3s" and
> -lunix: Watcom options from QNX 4. Neutrino (nto-qnx8.0.0) is GCC-based; both
> the cross compiler and the build-host gcc that compiles mksyntax reject -3s.
> Restrict the case to the old qnx4 host triplets.

Touches: `configure.ac`, `configure` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/bash && cd build/$QNX_ARCH/bash
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
bash_cv_dev_fd=absent \
bash_cv_dev_stdin=absent \
bash_cv_sys_named_pipes=present \
$OLDPWD/src/bash/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --without-bash-malloc \
    --disable-nls \
    --with-installed-readline \
    --with-curses
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- 5.3.9 = the 5.3 release tarball + GNU's official patches (patches/0000-gnu-official-patches.patch)
- Also linked at run time (found by scripts/gen-dependency-index): libiconv
- A cross build cannot test the target: configure took /dev/fd, /dev/stdin and "no named pipes" from guesses. QNX has no /dev/fd (and /dev/stdout cannot be opened), but FIFOs work: with these answers bash makes <( ) and >( ) from named pipes and handles /dev/fd/N, /dev/stdin, /dev/stdout and /dev/stderr in redirections itself.
- regcomp/regexec live in libregex on QNX: without it configure finds no regexec and [[ string =~ regex ]] is compiled out ("conditional binary operator expected").

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH bash`.

### 5. What it installs

15 files under `/usr/local`, 2 programs.

```
/usr/local/bin/bash
/usr/local/bin/bashbug
```

The complete list is `stage/<arch>/.manifest/bash` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa bash
ls dists/8.0/*/ | grep '^bash-'
```

This writes `bash-<ver>-r0.tar.gz` (run time) and `bash-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add bash
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/bash-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/bash-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_bash`](../../tests/src/) links bash the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-bash`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-bash
/usr/local/bin/qnx-port-tests/test_bash
```

```
== bash ==
  ok   ...
PASS bash
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_bash` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_bash`](../../tests/src/) -- a program linked against bash the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - bash runs (BASH_VERSION …)
   - script output matches (arrays, assoc arrays, functions, expansions)
   - return status and pipefail

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | bash 5.2.37-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/bash-5.2.37-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | bash 5.2.37-r2 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/bash-5.2.37-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bash 5.2.37-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/bash-5.2.37-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bash 5.3-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/bash-5.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bash 5.3-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/bash-5.3-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bash 5.3.9-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/aarch64le/bash-5.3.9-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bash 5.3.9-r1 | ✅ PASS | 2026-12-05 | [log](../../tests/logs/8.0.6/aarch64le/bash-5.3.9-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bash 5.3.9-r2 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/bash-5.3.9-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bash 5.3.9-r3 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/bash-5.3.9-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bash 5.3.9-r4 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/bash-5.3.9-r4.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bash 5.3.9-r5 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/bash-5.3.9-r5.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | bash 5.2.37-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/bash-5.2.37-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | bash 5.2.37-r2 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/bash-5.2.37-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bash 5.2.37-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/bash-5.2.37-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bash 5.3-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/bash-5.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bash 5.3-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/bash-5.3-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bash 5.3.9-r0 | ✅ PASS | 2026-12-04 | [log](../../tests/logs/8.0.6/x86_64/bash-5.3.9-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bash 5.3.9-r1 | ✅ PASS | 2026-12-05 | [log](../../tests/logs/8.0.6/x86_64/bash-5.3.9-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bash 5.3.9-r2 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/bash-5.3.9-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bash 5.3.9-r3 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/x86_64/bash-5.3.9-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bash 5.3.9-r4 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/bash-5.3.9-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bash 5.3.9-r5 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/bash-5.3.9-r5.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.3.9**. Kept from earlier: `5.2.37` ([recipe and patches](versions/5.2.37/)), `5.3` ([recipe and patches](versions/5.3/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add bash=<version>`), sources in `ported/bash/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates bash`; port one with `scripts/port-update bash`.

<details><summary>recipe.sh</summary>

```bash
VERSION=5.3.9
# 5.3.9 = the 5.3 release tarball + GNU's official patches (patches/0000-gnu-official-patches.patch)
TARBALL=https://ftp.gnu.org/gnu/bash/bash-5.3.tar.gz
SHA256=0d5cd86965f869a26cf64f4b71be7b96f90a3ba8b3d74e27e8e9d9d5550f31ba
# Also linked at run time (found by scripts/gen-dependency-index): libiconv
DEPS="ncurses readline libiconv"
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --without-bash-malloc --disable-nls --with-installed-readline --with-curses )
# A cross build cannot test the target: configure took /dev/fd, /dev/stdin
# and "no named pipes" from guesses. QNX has no /dev/fd (and /dev/stdout
# cannot be opened), but FIFOs work: with these answers bash makes
# <( ) and >( ) from named pipes and handles /dev/fd/N, /dev/stdin,
# /dev/stdout and /dev/stderr in redirections itself.
CONF_ENV=( bash_cv_dev_fd=absent bash_cv_dev_stdin=absent bash_cv_sys_named_pipes=present )
# regcomp/regexec live in libregex on QNX: without it configure finds no
# regexec and [[ string =~ regex ]] is compiled out ("conditional binary
# operator expected").
LDFLAGS_APPEND="-lregex"
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
