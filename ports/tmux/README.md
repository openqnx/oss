# tmux 3.8a

> Terminal multiplexer

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/tmux/tmux/releases/download/3.8a/tmux-3.8a.tar.gz |
| SHA-256 | `fabf29af2d69e2760f3d07aed912f281907290a25ec4459e31e4b8cff154d0c9` |
| Build system | GNU Autotools |
| QNX patches | 3 |
| Build dependencies | [`libevent`](../libevent/) [`ncurses`](../ncurses/) |
| Run-time dependencies | [`libevent`](../libevent/) [`ncurses`](../ncurses/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_tmux`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `tmux` (programs, shared libraries, run-time data) and `tmux-dev` (headers, pkg-config/CMake files, static libraries; needs `tmux`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`tmux`](https://openqnx.github.io/oss/package/x86_64/tmux.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/tmux.html)) · [`tmux-dev`](https://openqnx.github.io/oss/package/x86_64/tmux-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/tmux-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add tmux` (dependencies come along); one version: `apk add tmux=<version>` | `apk del tmux` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install tmux` (dependencies first) | `oss-get remove tmux` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`tmux-dev` the same way, by its own name (`apk add tmux-dev`, `oss-get install tmux-dev`, by hand with its own file and list `tmux-dev.list`); remove it before `tmux`, which it needs.

```sh
# on the QNX target, as root
apk add tmux tmux-dev
apk add qnx-test-tmux && /usr/local/bin/qnx-port-tests/test_tmux    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del tmux tmux-dev qnx-test-tmux
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/tmux.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/tmux.list
rm var/lib/manual/tmux.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild tmux` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild libevent ncurses
```

<details><summary>Full build chain (3)</summary>

[`libevent`](../libevent/) [`ncurses`](../ncurses/) [`openssl`](../openssl/)
</details>

### 2. Get the upstream source

```bash
URL=https://github.com/tmux/tmux/releases/download/3.8a/tmux-3.8a.tar.gz
mkdir -p dist src/tmux
curl -fL -o dist/$(basename $URL) $URL
echo "fabf29af2d69e2760f3d07aed912f281907290a25ec4459e31e4b8cff154d0c9  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/tmux --strip-components=1
```

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/tmux < ports/tmux/patches/0001-qnx-sa-restart-iov-max.patch
patch -p1 -d src/tmux < ports/tmux/patches/0002-qnx-daemon-keeps-fds.patch
patch -p1 -d src/tmux < ports/tmux/patches/0003-qnx-event-no-epoll.patch
```

**[`0001-qnx-sa-restart-iov-max.patch`](patches/0001-qnx-sa-restart-iov-max.patch)** — Provide SA_RESTART and IOV_MAX on QNX.

> - QNX's <signal.h> leaves SA_RESTART commented out ("not supported yet"), so
>   client.c and proc.c do not compile. tmux retries on EINTR already; asking
>   for no flag is the correct behaviour on QNX.
> - QNX's <limits.h> undefines IOV_MAX on purpose; the bundled imsg-buffer.c
>   sizes arrays with it. Use the kernel limit, UIO_MAXIOV from <sys/uio.h>.

Touches: `compat.h` · Upstream status: QNX-specific

**[`0002-qnx-daemon-keeps-fds.patch`](patches/0002-qnx-daemon-keeps-fds.patch)** — QNX daemon(1, 0) closes all descriptors: keep the client socketpair

Touches: `proc.c` · Upstream status: QNX-specific

**[`0003-qnx-event-no-epoll.patch`](patches/0003-qnx-event-no-epoll.patch)** — QNX: run tmux's event loop on poll(), not libevent's epoll emulation

Touches: `osdep-unknown.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/tmux && cd build/$QNX_ARCH/tmux
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
LIBS="-lregex" \
$OLDPWD/src/tmux/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --disable-utf8proc \
    --enable-static=no
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- tmux calls regcomp/regexec, which QNX keeps in libregex rather than libc.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH tmux`.

### 5. What it installs

2 files under `/usr/local`, 1 programs.

```
/usr/local/bin/tmux
```

The complete list is `stage/<arch>/.manifest/tmux` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa tmux
ls dists/8.0/*/ | grep '^tmux-'
```

This writes `tmux-<ver>-r0.tar.gz` (run time) and `tmux-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add tmux
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/tmux-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/tmux-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_tmux`](../../tests/src/) links tmux the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-tmux`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-tmux
/usr/local/bin/qnx-port-tests/test_tmux
```

```
== tmux ==
  ok   ...
PASS tmux
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_tmux` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_tmux`](../../tests/src/) -- a program linked against tmux the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - new-session -d (100x30, /bin/sh)
   - display-message format: …
   - send-keys ran a command; capture-pane shows sum=42
   - list-windows: 2
   - split-window: 2 panes in window 0
   - second window's command output captured
   - set-buffer / show-buffer
   - rename-session / has-session
   - kill-server

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | tmux 3.5a-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/tmux-3.5a-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | tmux 3.5a-r2 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/tmux-3.5a-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tmux 3.5a-r0 | ✅ PASS | 2026-11-22 | [log](../../tests/logs/8.0.6/aarch64le/tmux-3.5a-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tmux 3.8-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/tmux-3.8-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tmux 3.8-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/tmux-3.8-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tmux 3.8a-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/tmux-3.8a-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | tmux 3.5a-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/tmux-3.5a-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | tmux 3.5a-r2 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/tmux-3.5a-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tmux 3.5a-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/tmux-3.5a-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tmux 3.8-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/tmux-3.8-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tmux 3.8-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/tmux-3.8-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tmux 3.8a-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/tmux-3.8a-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.8a**. Kept from earlier: `3.5a` ([recipe and patches](versions/3.5a/)), `3.8` ([recipe and patches](versions/3.8/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add tmux=<version>`), sources in `ported/tmux/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates tmux`; port one with `scripts/port-update tmux`.

<details><summary>recipe.sh</summary>

```bash
VERSION=3.8a
TARBALL=https://github.com/tmux/tmux/releases/download/3.8a/tmux-3.8a.tar.gz
SHA256=fabf29af2d69e2760f3d07aed912f281907290a25ec4459e31e4b8cff154d0c9
DEPS="libevent ncurses"
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-utf8proc --enable-static=no )
# tmux calls regcomp/regexec, which QNX keeps in libregex rather than libc.
CONF_ENV=( LIBS="-lregex" )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
