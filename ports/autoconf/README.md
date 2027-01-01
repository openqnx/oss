# autoconf 2.73

> GNU tool for generating configure scripts from M4 macros

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://ftp.gnu.org/gnu/autoconf/autoconf-2.73.tar.xz |
| SHA-256 | `9fd672b1c8425fac2fa67fa0477b990987268b90ff36d5f016dae57be0d6b52e` |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_autoconf`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `autoconf` (programs, shared libraries, run-time data) and `autoconf-dev` (headers, pkg-config/CMake files, static libraries; needs `autoconf`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`autoconf`](https://openqnx.github.io/oss/package/x86_64/autoconf.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/autoconf.html)) · [`autoconf-dev`](https://openqnx.github.io/oss/package/x86_64/autoconf-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/autoconf-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add autoconf` (dependencies come along); one version: `apk add autoconf=<version>` | `apk del autoconf` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install autoconf` (dependencies first) | `oss-get remove autoconf` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`autoconf-dev` the same way, by its own name (`apk add autoconf-dev`, `oss-get install autoconf-dev`, by hand with its own file and list `autoconf-dev.list`); remove it before `autoconf`, which it needs.

```sh
# on the QNX target, as root
apk add autoconf autoconf-dev
apk add qnx-test-autoconf && /usr/local/bin/qnx-port-tests/test_autoconf    # its on-target test, from tests-8.0.6-<arch>
apk del autoconf autoconf-dev qnx-test-autoconf
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/autoconf.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/autoconf.list
rm var/lib/manual/autoconf.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild autoconf` performs exactly the same steps (2–5) in one command.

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
URL=https://ftp.gnu.org/gnu/autoconf/autoconf-2.73.tar.xz
mkdir -p dist src/autoconf
curl -fL -o dist/$(basename $URL) $URL
echo "9fd672b1c8425fac2fa67fa0477b990987268b90ff36d5f016dae57be0d6b52e  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/autoconf --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/autoconf < ports/autoconf/patches/0001-ac-exit-trap-keep-exit-status.patch
```

**[`0001-ac-exit-trap-keep-exit-status.patch`](patches/0001-ac-exit-trap-keep-exit-status.patch)** — autoconf: ac_exit_trap lost the exit status (every failed configure exited 0).

> 2.73 moved the exit trap's code into a shell function, ac_exit_trap,
> called as "ac_exit_trap $?". The function is written inside
> m4_define([_AC_INIT_PREPARE], ...) and reads its argument as a bare $1,
> which m4 replaces with _AC_INIT_PREPARE's own (empty) first argument: the
> generated configure says "exit_status=" and ends with "exit" after a
> successful rm, so a configure that stops with AC_MSG_ERROR or "exit 1"
> returns 0. Seen with XDT_CHECK_PACKAGE (xfce4-dev-tools): the "required
> package was not found" message came with exit status 0. Quote the
> parameter so the shell function gets its $1.

Touches: `lib/autoconf/general.m4` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/autoconf; B=build/$QNX_ARCH/autoconf; mkdir -p $B
```

```bash
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  local f
  for f in "$STAGE$PREFIX"/bin/*; do
    sed -i -e "1s|^#! */usr/bin/perl|#!$PREFIX/bin/perl|" -e "s|exec /usr/bin/perl |exec $PREFIX/bin/perl |g" \
      -e "/^my \$m4 = /s|'[^']*';|'$PREFIX/bin/m4';|" "$f"
  done
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- GNU Autoconf (configure script generator; needs perl and m4 on the target). Version as in the QNX Everywhere 8.0.4r1 image.
- The scripts are generated with the build machine's perl and m4 paths (#! /usr/bin/perl, and the GNU m4 autom4te runs). A QNX target has neither: point them at the installed perl and m4 (hazard 105).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH autoconf`.

### 5. What it installs

64 files under `/usr/local`, 7 programs.

```
/usr/local/bin/autoconf
/usr/local/bin/autoheader
/usr/local/bin/autom4te
/usr/local/bin/autoreconf
/usr/local/bin/autoscan
/usr/local/bin/autoupdate
/usr/local/bin/ifnames
```

The complete list is `stage/<arch>/.manifest/autoconf` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa autoconf
ls dists/8.0/*/ | grep '^autoconf-'
```

This writes `autoconf-<ver>-r0.tar.gz` (run time) and `autoconf-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add autoconf
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/autoconf-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/autoconf-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_autoconf`](../../tests/src/) links autoconf the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-autoconf`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-autoconf
/usr/local/bin/qnx-port-tests/test_autoconf
```

```
== autoconf ==
  ok   ...
PASS autoconf
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_autoconf` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_autoconf`](../../tests/src/) -- a program linked against autoconf the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - perl: …
   - autoconf --version (its own #! line): …
   - autoconf generated configure (… lines)
   - autoheader: config.h.in has #undef HAVE_TURBO
   - configure --version: …
   - configure ran on this sh
   - info.txt substituted
   - config.h: HAVE_TURBO 1, FLAVOUR_NAME \
   - defaults: no turbo, flavour=plain
   - a configure stopped by AC_MSG_ERROR exits non-zero (…)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | autoconf 2.72-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/autoconf-2.72-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | autoconf 2.72-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/autoconf-2.72-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | autoconf 2.72-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/autoconf-2.72-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | autoconf 2.73-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/autoconf-2.73-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | autoconf 2.73-r1 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/autoconf-2.73-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | autoconf 2.73-r2 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/autoconf-2.73-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | autoconf 2.73-r3 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/autoconf-2.73-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | autoconf 2.73-r4 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/autoconf-2.73-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | autoconf 2.72-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/autoconf-2.72-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | autoconf 2.72-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/autoconf-2.72-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | autoconf 2.72-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/autoconf-2.72-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | autoconf 2.73-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/autoconf-2.73-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | autoconf 2.73-r1 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/autoconf-2.73-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | autoconf 2.73-r2 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/x86_64/autoconf-2.73-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | autoconf 2.73-r3 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/autoconf-2.73-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | autoconf 2.73-r4 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/autoconf-2.73-r4.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.73**. Kept from earlier: `2.72` ([recipe and patches](versions/2.72/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add autoconf=<version>`), sources in `ported/autoconf/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates autoconf`; port one with `scripts/port-update autoconf`.

<details><summary>recipe.sh</summary>

```bash
# GNU Autoconf (configure script generator; needs perl and m4 on the target). Version as in the QNX Everywhere 8.0.4r1 image.
VERSION=2.73
TARBALL=https://ftp.gnu.org/gnu/autoconf/autoconf-2.73.tar.xz
SHA256=9fd672b1c8425fac2fa67fa0477b990987268b90ff36d5f016dae57be0d6b52e
BUILDSYS=autotools
CONF_ARGS_EXTRA=(  )

# The scripts are generated with the build machine's perl and m4 paths
# (#! /usr/bin/perl, and the GNU m4 autom4te runs). A QNX target has neither:
# point them at the installed perl and m4 (hazard 105).
RUNTIME_DEPS="perl m4"
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  local f
  for f in "$STAGE$PREFIX"/bin/*; do
    sed -i -e "1s|^#! */usr/bin/perl|#!$PREFIX/bin/perl|" -e "s|exec /usr/bin/perl |exec $PREFIX/bin/perl |g" \
      -e "/^my \$m4 = /s|'[^']*';|'$PREFIX/bin/m4';|" "$f"
  done
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
