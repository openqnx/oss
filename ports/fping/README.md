# fping 5.6

> Sends ICMP echo probes to many hosts and reports which are alive

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://fping.org/dist/fping-5.6.tar.gz |
| SHA-256 | `fb5a15e1ad5ce8f287383d985ba18818c83d2460c7a5df4f65b2362300035d93` |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_fping`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `fping` (programs, shared libraries, run-time data) and `fping-dev` (headers, pkg-config/CMake files, static libraries; needs `fping`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`fping`](https://openqnx.github.io/oss/package/x86_64/fping.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/fping.html)) · [`fping-dev`](https://openqnx.github.io/oss/package/x86_64/fping-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/fping-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add fping` (dependencies come along); one version: `apk add fping=<version>` | `apk del fping` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install fping` (dependencies first) | `oss-get remove fping` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`fping-dev` the same way, by its own name (`apk add fping-dev`, `oss-get install fping-dev`, by hand with its own file and list `fping-dev.list`); remove it before `fping`, which it needs.

```sh
# on the QNX target, as root
apk add fping fping-dev
apk add qnx-test-fping && /usr/local/bin/qnx-port-tests/test_fping    # its on-target test, from tests-8.0.6-<arch>
apk del fping fping-dev qnx-test-fping
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/fping.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/fping.list
rm var/lib/manual/fping.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild fping` performs exactly the same steps (2–5) in one command.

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
URL=https://fping.org/dist/fping-5.6.tar.gz
mkdir -p dist src/fping
curl -fL -o dist/$(basename $URL) $URL
echo "fb5a15e1ad5ce8f287383d985ba18818c83d2460c7a5df4f65b2362300035d93  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/fping --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/fping < ports/fping/patches/0001-no-sa-restart.patch
```

**[`0001-no-sa-restart.patch`](patches/0001-no-sa-restart.patch)** — QNX has no SA_RESTART: an interrupted call returns EINTR, which the main loop

> handles.

Touches: `src/fping.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/fping && cd build/$QNX_ARCH/fping
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
$OLDPWD/src/fping/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --enable-ipv4 \
    --enable-ipv6
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- fping: sends ICMP echo requests to many hosts at once and reports which answer; for scripts (exit status, "-a" alive, "-u" unreachable, "-g" address ranges, "-J" JSON) and for loss and round-trip statistics ("-c"). IPv4 and IPv6. ICMP needs a raw socket: run it as root, as ping.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH fping`.

### 5. What it installs

2 files under `/usr/local`, 1 programs.

```
/usr/local/sbin/fping
```

The complete list is `stage/<arch>/.manifest/fping` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa fping
ls dists/8.0/*/ | grep '^fping-'
```

This writes `fping-<ver>-r0.tar.gz` (run time) and `fping-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add fping
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/fping-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/fping-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_fping`](../../tests/src/) links fping the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-fping`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-fping
/usr/local/bin/qnx-port-tests/test_fping
```

```
== fping ==
  ok   ...
PASS fping
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_fping` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_fping`](../../tests/src/) -- a program linked against fping the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version
   - 127.0.0.1 is alive
   - 3 probes, no loss
   - range
   - JSON
   - ::1 is alive
   - unknown name: exit 2
   - unknown option: exit …

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fping 5.6-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/fping-5.6-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fping 5.6-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/fping-5.6-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.6**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add fping=<version>`), sources in `ported/fping/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates fping`; port one with `scripts/port-update fping`.

<details><summary>recipe.sh</summary>

```bash
# fping: sends ICMP echo requests to many hosts at once and reports which
# answer; for scripts (exit status, "-a" alive, "-u" unreachable, "-g" address
# ranges, "-J" JSON) and for loss and round-trip statistics ("-c").
# IPv4 and IPv6. ICMP needs a raw socket: run it as root, as ping.
VERSION=5.6
TARBALL=https://fping.org/dist/fping-5.6.tar.gz
SHA256=fb5a15e1ad5ce8f287383d985ba18818c83d2460c7a5df4f65b2362300035d93
DEPS=""
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --enable-ipv4 --enable-ipv6 )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
