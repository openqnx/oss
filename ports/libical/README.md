# libical 4.0.9

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/libical/libical.git (tag `v4.0.9`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | [`icu`](../icu/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libical`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libical` (programs, shared libraries, run-time data) and `libical-dev` (headers, pkg-config/CMake files, static libraries; needs `libical`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libical`](https://openqnx.github.io/oss/package/x86_64/libical.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libical.html)) · [`libical-dev`](https://openqnx.github.io/oss/package/x86_64/libical-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libical-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libical` (dependencies come along); one version: `apk add libical=<version>` | `apk del libical` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libical` (dependencies first) | `oss-get remove libical` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libical-dev` the same way, by its own name (`apk add libical-dev`, `oss-get install libical-dev`, by hand with its own file and list `libical-dev.list`); remove it before `libical`, which it needs.

```sh
# on the QNX target, as root
apk add libical libical-dev
apk add qnx-test-libical && /usr/local/bin/qnx-port-tests/test_libical    # its on-target test, from tests-8.0.6-<arch>-l
apk del libical libical-dev qnx-test-libical
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libical.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libical.list
rm var/lib/manual/libical.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libical` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v4.0.9 --recurse-submodules --shallow-submodules \
    https://github.com/libical/libical.git src/libical
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/libical -B build/$QNX_ARCH/libical -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_TESTING=OFF \
      -DLIBICAL_JAVA_BINDINGS=False \
      -DLIBICAL_GLIB=False \
      -DLIBICAL_GOBJECT_INTROSPECTION=False \
      -DLIBICAL_GLIB_VAPI=False \
      -DLIBICAL_BUILD_DOCS=False \
      -DLIBICAL_ENABLE_BUILTIN_TZDATA=True
cmake --build build/$QNX_ARCH/libical -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/libical
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- libical: iCalendar (RFC 5545) library: parse, build and expand calendar events. Ported by request; see ports/libical/README.md. C and C++ libraries only: no Java, GLib, introspection or Vala bindings and no docs (host tools the cross build lacks). Built-in time zone data: QNX targets usually have no /usr/share/zoneinfo.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libical`.

### 5. What it installs

588 files under `/usr/local`: 18 shared-library entries, 72 headers.

```
/usr/local/lib/libical.so
/usr/local/lib/libical.so.4.0
/usr/local/lib/libical.so.4.0.9
/usr/local/lib/libical_cxx.so
/usr/local/lib/libical_cxx.so.4.0
/usr/local/lib/libical_cxx.so.4.0.9
/usr/local/lib/libicalss.so
/usr/local/lib/libicalss.so.4.0
/usr/local/lib/libicalss.so.4.0.9
/usr/local/lib/libicalss_cxx.so
/usr/local/lib/libicalss_cxx.so.4.0
/usr/local/lib/libicalss_cxx.so.4.0.9
/usr/local/lib/libicalvcal.so
/usr/local/lib/libicalvcal.so.4.0
/usr/local/lib/libicalvcal.so.4.0.9
/usr/local/lib/libicalvcard.so
...
```

The complete list is `stage/<arch>/.manifest/libical` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libical
ls dists/8.0/*/ | grep '^libical-'
```

This writes `libical-<ver>-r0.tar.gz` (run time) and `libical-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libical
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libical-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libical-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libical`](../../tests/src/) links libical the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libical`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libical
/usr/local/bin/qnx-port-tests/test_libical
```

```
== libical ==
  ok   ...
PASS libical
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libical` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libical`](../../tests/src/) -- a program linked against libical the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - parse VCALENDAR
   - VEVENT found
   - SUMMARY
   - UID
   - DTSTART 2024-01-05 09:00
   - duration 90 minutes
   - 2024-01-05 is a Friday (day 6)
   - RRULE parsed
   - recurrence expands to Jan 5, 12, 19, 26
   - last day of month: 31, 29 (leap), 31
   - built-in zone Europe/Berlin
   - UTC 12:00 -> Berlin 14:00 in summer
   - serialise VTODO

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libical 4.0.8-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/libical-4.0.8-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libical 4.0.9-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/libical-4.0.9-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libical 4.0.9-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/libical-4.0.9-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libical 4.0.9-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libical-4.0.9-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libical 4.0.8-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/libical-4.0.8-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libical 4.0.9-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/libical-4.0.9-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libical 4.0.9-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/libical-4.0.9-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libical 4.0.9-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libical-4.0.9-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.0.9**. Kept from earlier: `4.0.8` ([recipe and patches](versions/4.0.8/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libical=<version>`), sources in `ported/libical/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libical`; port one with `scripts/port-update libical`.

<details><summary>recipe.sh</summary>

```bash
# libical: iCalendar (RFC 5545) library: parse, build and expand calendar events. Ported by request; see ports/libical/README.md.
# C and C++ libraries only: no Java, GLib, introspection or Vala bindings and no docs (host tools
# the cross build lacks). Built-in time zone data: QNX targets usually have no /usr/share/zoneinfo.
VERSION=4.0.9; GIT=https://github.com/libical/libical.git; REF=v4.0.9
DEPS=""            # components it needs first (ports/<name>), space separated
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DLIBICAL_JAVA_BINDINGS=False -DLIBICAL_GLIB=False
                   -DLIBICAL_GOBJECT_INTROSPECTION=False -DLIBICAL_GLIB_VAPI=False -DLIBICAL_BUILD_DOCS=False
                   -DLIBICAL_ENABLE_BUILTIN_TZDATA=True )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
