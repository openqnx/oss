# nng 2.1.0

> nanomsg-next-gen lightweight messaging library (pub/sub, req/rep and more)

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/nanomsg/nng.git (tag `v2.1.0`) |
| Build system | CMake |
| QNX patches | 2 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_nng`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `nng` (programs, shared libraries, run-time data) and `nng-dev` (headers, pkg-config/CMake files, static libraries; needs `nng`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`nng`](https://openqnx.github.io/oss/package/x86_64/nng.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/nng.html)) · [`nng-dev`](https://openqnx.github.io/oss/package/x86_64/nng-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/nng-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add nng` (dependencies come along); one version: `apk add nng=<version>` | `apk del nng` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install nng` (dependencies first) | `oss-get remove nng` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`nng-dev` the same way, by its own name (`apk add nng-dev`, `oss-get install nng-dev`, by hand with its own file and list `nng-dev.list`); remove it before `nng`, which it needs.

```sh
# on the QNX target, as root
apk add nng nng-dev
apk add qnx-test-nng && /usr/local/bin/qnx-port-tests/test_nng    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del nng nng-dev qnx-test-nng
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/nng.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/nng.list
rm var/lib/manual/nng.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild nng` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v2.1.0 --recurse-submodules --shallow-submodules \
    https://github.com/nanomsg/nng.git src/nng
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/nng < ports/nng/patches/0001-posix-udp-errno-h.patch
patch -p1 -d src/nng < ports/nng/patches/0002-qnx-poll-thread-stop-flag.patch
```

**[`0001-posix-udp-errno-h.patch`](patches/0001-posix-udp-errno-h.patch)** — Do not include <sys/errno.h>.

> <sys/errno.h> is a Linux/BSD-internal header; POSIX only specifies <errno.h>
> and QNX does not ship the other one. posix_udp.c includes <errno.h> a few
> lines further down, so the line is only dropped.

Touches: `src/platform/posix/posix_udp.c` · Upstream status: QNX-specific

**[`0002-qnx-poll-thread-stop-flag.patch`](patches/0002-qnx-poll-thread-stop-flag.patch)** — Stop the poll() poller thread with a flag, not only on POLLHUP.

> nni_poll_pq_destroy() writes one byte to the waker pipe, closes the write
> end and joins the poller thread; the thread leaves its loop only when the
> read end of the waker pipe shows POLLHUP. POSIX asks for POLLHUP there, but
> on QNX 8.0.6 a pipe whose write end is closed reports POLLIN only (read()
> returns 0), also on every later poll(). The thread then spins through
> poll() -> POLLIN -> empty read and never ends, so nng_fini() never returns
> from the join: every program that calls nng_fini() hangs at exit.
>
> destroy now also sets a flag under the pollq mutex before it raises the
> pipe, and the thread checks the flag whenever the waker pipe woke it. The
> POLLHUP path is kept, so nothing changes where the pipe reports it. The
> flag is a new member: "closed" is not reused because nni_posix_pfd_stop()
> branches on it. nng 1.x stopped this thread with a flag as well.

Touches: `src/platform/posix/posix_pollq_poll.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/nng -B build/$QNX_ARCH/nng -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DNNG_TESTS=OFF \
      -DNNG_TOOLS=ON \
      -DNNG_ENABLE_NNGCAT=ON \
      -DNNG_HAVE_EPOLL=OFF \
      -DNNG_POLLQ_POLLER=poll
cmake --build build/$QNX_ARCH/nng -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/nng
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- nng 2 changes the API (docs/ref/migrate/nng1.md: nng_init() is required, nng_close -> nng_socket_close, NNG_FLAG_ALLOC and the per-protocol headers are gone) and the soname (libnng.so.1 -> libnng.so.2). 1.9.0 is kept in versions/1.9.0; nothing here links nng (nanomq builds its own fork). QNX 8 epoll (libepoll) has no EPOLLONESHOT, which nng's epoll poller is built on. nng picks its poller from what it detects, so pre-answer the epoll probe as "absent" and it falls back to the portable poll() poller. nng 2 also lets the poller be named (NNG_POLLQ_POLLER): poll, said both ways. (QNX has no kqueue either, which 2.x would prefer to epoll.)

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH nng`.

### 5. What it installs

13 files under `/usr/local`: 3 shared-library entries, 1 programs, 3 headers.

```
/usr/local/lib/libnng.so
/usr/local/lib/libnng.so.2
/usr/local/lib/libnng.so.2.1.0
/usr/local/bin/nngcat
```

The complete list is `stage/<arch>/.manifest/nng` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa nng
ls dists/8.0/*/ | grep '^nng-'
```

This writes `nng-<ver>-r0.tar.gz` (run time) and `nng-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add nng
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/nng-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/nng-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_nng`](../../tests/src/) links nng the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-nng`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-nng
/usr/local/bin/qnx-port-tests/test_nng
```

```
== nng ==
  ok   ...
PASS nng
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_nng` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_nng`](../../tests/src/) -- a program linked against nng the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - nng_init
   - library and header are nng 2
   - inproc req/rep (ping, pong)
   - tcp req/rep (ping, pong)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | nng 1.9.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/nng-1.9.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nng 1.9.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/nng-1.9.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nng 1.9.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/nng-1.9.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nng 2.1.0-r0 | ❌ FAIL | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/nng-2.1.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nng 2.1.0-r1 | ✅ PASS | 2026-12-17 | [log](../../tests/logs/8.0.6/aarch64le/nng-2.1.0-r1.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | nng 1.9.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/nng-1.9.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nng 1.9.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/nng-1.9.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nng 1.9.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/nng-1.9.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nng 2.1.0-r0 | ❌ FAIL | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/nng-2.1.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nng 2.1.0-r1 | ✅ PASS | 2026-12-17 | [log](../../tests/logs/8.0.6/x86_64/nng-2.1.0-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.1.0**. Kept from earlier: `1.9.0` ([recipe and patches](versions/1.9.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add nng=<version>`), sources in `ported/nng/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates nng`; port one with `scripts/port-update nng`.

<details><summary>recipe.sh</summary>

```bash
VERSION=2.1.0; GIT=https://github.com/nanomsg/nng.git; REF=v2.1.0
# nng 2 changes the API (docs/ref/migrate/nng1.md: nng_init() is required,
# nng_close -> nng_socket_close, NNG_FLAG_ALLOC and the per-protocol headers
# are gone) and the soname (libnng.so.1 -> libnng.so.2). 1.9.0 is kept in
# versions/1.9.0; nothing here links nng (nanomq builds its own fork).
# QNX 8 epoll (libepoll) has no EPOLLONESHOT, which nng's epoll poller is
# built on. nng picks its poller from what it detects, so pre-answer the epoll
# probe as "absent" and it falls back to the portable poll() poller. nng 2
# also lets the poller be named (NNG_POLLQ_POLLER): poll, said both ways.
# (QNX has no kqueue either, which 2.x would prefer to epoll.)
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DNNG_TESTS=OFF -DNNG_TOOLS=ON -DNNG_ENABLE_NNGCAT=ON
                   -DNNG_HAVE_EPOLL=OFF -DNNG_POLLQ_POLLER=poll )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
