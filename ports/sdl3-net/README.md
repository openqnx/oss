# sdl3-net 3.2.0

> Portable network library for SDL3

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/libsdl-org/SDL_net.git (tag `release-3.2.0`) |
| Build system | CMake |
| QNX patches | 2 |
| Build dependencies | [`sdl3`](../sdl3/) |
| Run-time dependencies | [`sdl3`](../sdl3/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_sdl3_net`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `sdl3-net` (programs, shared libraries, run-time data) and `sdl3-net-dev` (headers, pkg-config/CMake files, static libraries; needs `sdl3-net`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`sdl3-net`](https://openqnx.github.io/oss/package/x86_64/sdl3-net.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sdl3-net.html)) · [`sdl3-net-dev`](https://openqnx.github.io/oss/package/x86_64/sdl3-net-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sdl3-net-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add sdl3-net` (dependencies come along); one version: `apk add sdl3-net=<version>` | `apk del sdl3-net` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install sdl3-net` (dependencies first) | `oss-get remove sdl3-net` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`sdl3-net-dev` the same way, by its own name (`apk add sdl3-net-dev`, `oss-get install sdl3-net-dev`, by hand with its own file and list `sdl3-net-dev.list`); remove it before `sdl3-net`, which it needs.

```sh
# on the QNX target, as root
apk add sdl3-net sdl3-net-dev
apk add qnx-test-sdl3-net && /usr/local/bin/qnx-port-tests/test_sdl3_net    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del sdl3-net sdl3-net-dev qnx-test-sdl3-net
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/sdl3-net.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/sdl3-net.list
rm var/lib/manual/sdl3-net.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild sdl3-net` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (34 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild sdl3
```

<details><summary>Full build chain (34)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxcursor`](../libxcursor/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxfixes`](../libxfixes/) [`libxi`](../libxi/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrandr`](../libxrandr/) [`libxrender`](../libxrender/) [`libxscrnsaver`](../libxscrnsaver/) [`libxtst`](../libxtst/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`sdl3`](../sdl3/) [`sqlite`](../sqlite/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b release-3.2.0 --recurse-submodules --shallow-submodules \
    https://github.com/libsdl-org/SDL_net.git src/sdl3-net
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/sdl3-net < ports/sdl3-net/patches/0001-pkgconfig-install-prefix.patch
patch -p1 -d src/sdl3-net < ports/sdl3-net/patches/0002-check-so-error-on-connect.patch
```

**[`0001-pkgconfig-install-prefix.patch`](patches/0001-pkgconfig-install-prefix.patch)** — sdl3-net.pc: prefix is the install prefix, not CMAKE_PREFIX_PATH

> The non-relocatable branch of the pkg-config file sets prefix= from
> CMAKE_PREFIX_PATH -- the list of directories CMake searches for
> dependencies -- instead of CMAKE_INSTALL_PREFIX. In a cross build that
> list holds the staging and SDK directories, so sdl3-net.pc came out as
> "prefix=/usr/local;<staging>/linkroot/<arch>/usr": a build-machine path in
> the installed file, and -I/-L flags that point nowhere on the target. (A
> native build without CMAKE_PREFIX_PATH gets an empty prefix, i.e. -I/include.)
> SDL_image, SDL_mixer and SDL_ttf use CMAKE_INSTALL_PREFIX at the same spot;
> this does the same.

Touches: `CMakeLists.txt` · Upstream status: Pending (upstream main has the same line, checked 2026-12-20)

**[`0002-check-so-error-on-connect.patch`](patches/0002-check-so-error-on-connect.patch)** — Check SO_ERROR before taking a writable socket as connected

> NET_WaitUntilInputAvailable() takes POLLOUT on a pending stream socket as a
> completed connection unless POLLERR/POLLHUP/POLLNVAL came with it. A
> non-blocking connect() to a closed port on QNX's io-sock can come back
> writable alone, so NET_WaitUntilConnected() reported NET_SUCCESS for a
> refused connection (test_sdl3_net "connecting to a closed port fails",
> seen in most test runs). POSIX says the result of a non-blocking
> connect is read with getsockopt(SO_ERROR) once the socket is writable:
> do that, as the POLLERR branch above already does.

Touches: `src/SDL_net.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/sdl3-net -B build/$QNX_ARCH/sdl3-net -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DBUILD_SHARED_LIBS=ON \
      -DSDLNET_SAMPLES=OFF
cmake --build build/$QNX_ARCH/sdl3-net -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/sdl3-net
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- SDL3_net: portable TCP/UDP networking for SDL3, the SDL3 counterpart of sdl2-net. SDL_net 3 is a new, non-blocking API (NET_*) with its own soname (libSDL3_net.so.0) and headers (SDL3_net/), so it installs next to sdl2-net. It uses the BSD socket path; local addresses come from getifaddrs(), which QNX has (Linux uses netlink instead). The sample programs are not built.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH sdl3-net`.

### 5. What it installs

10 files under `/usr/local`: 3 shared-library entries, 1 headers.

```
/usr/local/lib/libSDL3_net.so
/usr/local/lib/libSDL3_net.so.0
/usr/local/lib/libSDL3_net.so.0.2.0
```

The complete list is `stage/<arch>/.manifest/sdl3-net` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa sdl3-net
ls dists/8.0/*/ | grep '^sdl3-net-'
```

This writes `sdl3-net-<ver>-r0.tar.gz` (run time) and `sdl3-net-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add sdl3-net
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/sdl3-net-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/sdl3-net-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_sdl3_net`](../../tests/src/) links sdl3-net the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-sdl3-net`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-sdl3-net
/usr/local/bin/qnx-port-tests/test_sdl3_net
```

```
== sdl3-net ==
  ok   ...
PASS sdl3-net
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_sdl3_net` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_sdl3_net`](../../tests/src/) -- a program linked against sdl3-net the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - SDL3_net version 3.2
   - SDL_Init(0) + NET_Init
   - resolve 127.0.0.1
   - address string 127.0.0.1
   - address bytes: an AF_INET sockaddr for 127.0.0.1
   - two resolutions compare equal
   - NET_GetLocalAddresses lists at least one
   - TCP server on 127.0.0.1
   - NET_CreateClient
   - server accepted the client
   - client connected
   - peer address of the accepted socket is 127.0.0.1
   - client queued 256 KiB
   - 256 KiB arrived complete and in order
   - server writes a reply
   - client reads the reply unchanged
   - server sees the end of the stream after the client closed
   - connecting to a closed port fails
   - two UDP sockets on 127.0.0.1
   - send two datagrams
   - both datagrams arrived with their payloads
   - sender address 127.0.0.1 and port reported

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3-net 3.2.0-r0 | ❌ FAIL | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/sdl3-net-3.2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3-net 3.2.0-r1 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/sdl3-net-3.2.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3-net 3.2.0-r0 | ❌ FAIL | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/sdl3-net-3.2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sdl3-net 3.2.0-r1 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/sdl3-net-3.2.0-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.2.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add sdl3-net=<version>`), sources in `ported/sdl3-net/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates sdl3-net`; port one with `scripts/port-update sdl3-net`.

<details><summary>recipe.sh</summary>

```bash
# SDL3_net: portable TCP/UDP networking for SDL3, the SDL3 counterpart of
# sdl2-net. SDL_net 3 is a new, non-blocking API (NET_*) with its own soname
# (libSDL3_net.so.0) and headers (SDL3_net/), so it installs next to sdl2-net.
# It uses the BSD socket path; local addresses come from getifaddrs(), which
# QNX has (Linux uses netlink instead). The sample programs are not built.
VERSION=3.2.0; GIT=https://github.com/libsdl-org/SDL_net.git; REF=release-3.2.0
DEPS="sdl3"
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DSDLNET_SAMPLES=OFF )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
