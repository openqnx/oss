# usrsctp 0.9.5.0

> usrsctp: SCTP in user space (UDP encapsulation, raw IP, or packets handed to the application as for WebRTC data channels) -- libusrsctp

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/sctplab/usrsctp.git (tag `0.9.5.0`) |
| Build system | Meson |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_usrsctp`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `usrsctp` (programs, shared libraries, run-time data) and `usrsctp-dev` (headers, pkg-config/CMake files, static libraries; needs `usrsctp`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`usrsctp`](https://openqnx.github.io/oss/package/x86_64/usrsctp.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/usrsctp.html)) · [`usrsctp-dev`](https://openqnx.github.io/oss/package/x86_64/usrsctp-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/usrsctp-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add usrsctp` (dependencies come along); one version: `apk add usrsctp=<version>` | `apk del usrsctp` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install usrsctp` (dependencies first) | `oss-get remove usrsctp` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`usrsctp-dev` the same way, by its own name (`apk add usrsctp-dev`, `oss-get install usrsctp-dev`, by hand with its own file and list `usrsctp-dev.list`); remove it before `usrsctp`, which it needs.

```sh
# on the QNX target, as root
apk add usrsctp usrsctp-dev
apk add qnx-test-usrsctp && /usr/local/bin/qnx-port-tests/test_usrsctp    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del usrsctp usrsctp-dev qnx-test-usrsctp
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/usrsctp.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/usrsctp.list
rm var/lib/manual/usrsctp.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild usrsctp` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b 0.9.5.0 --recurse-submodules --shallow-submodules \
    https://github.com/sctplab/usrsctp.git src/usrsctp
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/usrsctp < ports/usrsctp/patches/0001-qnx-system-support.patch
```

**[`0001-qnx-system-support.patch`](patches/0001-qnx-system-support.patch)** — Build on QNX: system entry, BSD socket layout, random numbers, helpers.

> usrsctp keeps a list of systems in its build files and in a few sources,
> and stops on any other ("Unknown system: qnx", "Unknown platform. Please
> provide platform specific RNG."). QNX is added:
>
> - meson.build: sockets are in libsocket, and the project's c_std=c99 hides
>   struct sockaddr_in6 and the other BSD socket declarations of the QNX
>   headers unless _QNX_SOURCE is defined.
> - usrsctp.h: QNX socket addresses carry a length byte (sa_len, sin_len), so
>   struct sockaddr_conn takes the BSD layout (sconn_len, sconn_family); the
>   stack copies addresses by that length.
> - user_environment.c: QNX libc has no arc4random_buf() or getrandom();
>   random bytes are read from /dev/urandom, as on the other systems without
>   such a call.
> - user_ip6_var.h: <netinet6/in6.h> already defines struct route_in6.
> - sctp_os_userspace.h: <sys/socket.h> gives CMSG_ALIGN() to the network
>   stack only; applications get the same macro as __CMSG_ALIGN().
> - timingsafe_bcmp() is not in QNX libc: the bundled one is used.
> - The stack's threads are named with pthread_setname_np(), which shows them
>   in pidin.
> - user_socket.c: the QNX network stack takes the ip_len of a raw IPv4
>   packet sent with IP_HDRINCL in network byte order (as FreeBSD 11 and
>   later do).

Touches: `meson.build`, `usrsctplib/netinet/sctp_os_userspace.h`, `usrsctplib/netinet/sctp_userspace.c`, `usrsctplib/user_environment.c`, `usrsctplib/user_ip6_var.h`, `usrsctplib/user_socket.c` … · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/usrsctp src/usrsctp \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dsctp_debug=true \
      -Dsctp_build_programs=false
ninja -C build/$QNX_ARCH/usrsctp
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/usrsctp install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- usrsctp: SCTP (Stream Control Transmission Protocol, RFC 9260) as a user-space library -- the FreeBSD kernel stack built to run in a process, over UDP encapsulation (RFC 6951), raw IP sockets, or with the packets handed to the application (AF_CONN), which is how WebRTC data channels carry SCTP inside DTLS. GStreamer's sctpenc/sctpdec and webrtcbin use it.
- The Meson build names the library libusrsctp.so.2 and writes usrsctp.pc from the real installation directories. IPv4 and IPv6 are on by default. sctp_debug: keeps the debug messages a program can ask for through the printf callback of usrsctp_init() (off unless the program turns them on). The example programs are not installed by upstream's build: not built. QNX support is patches/0001 (upstream's build files have no QNX entry).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH usrsctp`.

### 5. What it installs

6 files under `/usr/local`: 3 shared-library entries, 1 headers.

```
/usr/local/lib/libusrsctp.so
/usr/local/lib/libusrsctp.so.2
/usr/local/lib/libusrsctp.so.2.0.0
```

The complete list is `stage/<arch>/.manifest/usrsctp` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa usrsctp
ls dists/8.0/*/ | grep '^usrsctp-'
```

This writes `usrsctp-<ver>-r0.tar.gz` (run time) and `usrsctp-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add usrsctp
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/usrsctp-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/usrsctp-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_usrsctp`](../../tests/src/) links usrsctp the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-usrsctp`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-usrsctp
/usr/local/bin/qnx-port-tests/test_usrsctp
```

```
== usrsctp ==
  ok   ...
PASS usrsctp
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_usrsctp` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_usrsctp`](../../tests/src/) -- a program linked against usrsctp the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - sysctl values read back as set
   - CRC32c of \"123456789\" is e3069283 (stored low byte first)
   - two AF_CONN SCTP sockets
   - SO_SNDBUF and SO_RCVBUF of 1 MiB read back
   - SCTP_NODELAY and SCTP_INITMSG (8 streams) read back
   - bind both ends to port 5001, listen
   - connect and accept: the association is up
   - SCTP_RECVRCVINFO on both ends
   - peer and local addresses: family AF_CONN, port 5001
   - a 200000-byte message on stream 5 is fragmented and reassembled unchanged
   - the echo of it arrives at the client (server to client direction)
   - usrsctp_sendv with an explicit AF_CONN destination address
   - after shutdown(SHUT_WR) on the client the server reads end of stream
   - AF_INET listener on 127.0.0.1 port 6001 with UDP encapsulation
   - usrsctp_finish once every socket is closed

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | usrsctp 0.9.5.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/usrsctp-0.9.5.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | usrsctp 0.9.5.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/usrsctp-0.9.5.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.9.5.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add usrsctp=<version>`), sources in `ported/usrsctp/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates usrsctp`; port one with `scripts/port-update usrsctp`.

<details><summary>recipe.sh</summary>

```bash
# usrsctp: SCTP (Stream Control Transmission Protocol, RFC 9260) as a
# user-space library -- the FreeBSD kernel stack built to run in a process,
# over UDP encapsulation (RFC 6951), raw IP sockets, or with the packets
# handed to the application (AF_CONN), which is how WebRTC data channels
# carry SCTP inside DTLS. GStreamer's sctpenc/sctpdec and webrtcbin use it.
VERSION=0.9.5.0; GIT=https://github.com/sctplab/usrsctp.git; REF=0.9.5.0
BUILDSYS=meson
# The Meson build names the library libusrsctp.so.2 and writes usrsctp.pc
# from the real installation directories. IPv4 and IPv6 are on by default.
# sctp_debug: keeps the debug messages a program can ask for through the
# printf callback of usrsctp_init() (off unless the program turns them on).
# The example programs are not installed by upstream's build: not built.
# QNX support is patches/0001 (upstream's build files have no QNX entry).
MESON_ARGS_EXTRA=( -Dsctp_debug=true -Dsctp_build_programs=false )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
