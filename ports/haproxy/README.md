# haproxy 3.4.11

> haproxy: TCP and HTTP reverse proxy and load balancer

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://www.haproxy.org/download/3.4/src/haproxy-3.4.11.tar.gz |
| SHA-256 | `1aa2b702e4a8a9ee59840cfc93ee267df0184b8d8405807c54795ef91972efb7` |
| Build system | custom (see recipe) |
| QNX patches | 3 |
| Build dependencies | [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`lua`](../lua/) [`libxcrypt`](../libxcrypt/) |
| Run-time dependencies | [`libxcrypt`](../libxcrypt/) [`lua`](../lua/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_haproxy`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `haproxy` (programs, shared libraries, run-time data) and `haproxy-dev` (headers, pkg-config/CMake files, static libraries; needs `haproxy`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`haproxy`](https://openqnx.github.io/oss/package/x86_64/haproxy.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/haproxy.html)) · [`haproxy-dev`](https://openqnx.github.io/oss/package/x86_64/haproxy-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/haproxy-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add haproxy` (dependencies come along); one version: `apk add haproxy=<version>` | `apk del haproxy` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install haproxy` (dependencies first) | `oss-get remove haproxy` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`haproxy-dev` the same way, by its own name (`apk add haproxy-dev`, `oss-get install haproxy-dev`, by hand with its own file and list `haproxy-dev.list`); remove it before `haproxy`, which it needs.

```sh
# on the QNX target, as root
apk add haproxy haproxy-dev
apk add qnx-test-haproxy && /usr/local/bin/qnx-port-tests/test_haproxy    # its on-target test, from tests-8.0.6-<arch>
apk del haproxy haproxy-dev qnx-test-haproxy
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/haproxy.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/haproxy.list
rm var/lib/manual/haproxy.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild haproxy` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (6 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild openssl pcre2 lua libxcrypt
```

<details><summary>Full build chain (6)</summary>

[`bzip2`](../bzip2/) [`libxcrypt`](../libxcrypt/) [`lua`](../lua/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
URL=https://www.haproxy.org/download/3.4/src/haproxy-3.4.11.tar.gz
mkdir -p dist src/haproxy
curl -fL -o dist/$(basename $URL) $URL
echo "1aa2b702e4a8a9ee59840cfc93ee267df0184b8d8405807c54795ef91972efb7  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/haproxy --strip-components=1
```

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/haproxy < ports/haproxy/patches/0001-count-cpus-on-qnx.patch
patch -p1 -d src/haproxy < ports/haproxy/patches/0002-hlua-constant-max.patch
patch -p1 -d src/haproxy < ports/haproxy/patches/0003-no-link-h.patch
```

**[`0001-count-cpus-on-qnx.patch`](patches/0001-count-cpus-on-qnx.patch)** — Count the CPUs on QNX

> This is a change for QNX. haproxy starts one thread for each CPU it may use,
> but it learns their number from its CPU affinity code, which has no QNX part.
> Without it haproxy ran with a single thread unless "nbthread" was set. Ask
> sysconf().

Touches: `src/thread.c` · Upstream status: Inappropriate [QNX-specific]

**[`0002-hlua-constant-max.patch`](patches/0002-hlua-constant-max.patch)** — hlua_fcn: use _MAX() for the size of an array

> This is a change for QNX. MAX() is a statement expression where the system's
> <sys/param.h> does not define it, as on QNX, and cannot give the size of an
> array outside a function. haproxy has _MAX() for such places.

Touches: `src/hlua_fcn.c` · Upstream status: Pending

**[`0003-no-link-h.patch`](patches/0003-no-link-h.patch)** — tools: no <link.h> on QNX

> This is a change for QNX, which has no <link.h>. What tools.c uses there,
> dladdr() and dlsym(), comes from <dlfcn.h>.

Touches: `src/tools.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/haproxy; B=build/$QNX_ARCH/haproxy; mkdir -p $B
```

```bash
do_configure() { cp -a "$S/." "$B/"; }
```

```bash
do_build() { make -k -C "$B" -j"$(nproc)" "${HAPROXY_MAKE[@]}"; }
```

```bash
do_install() {
  make -C "$B" "${HAPROXY_MAKE[@]}" DESTDIR="$STAGE" PREFIX="$PREFIX" DOCDIR="$PREFIX/share/doc/haproxy" install
  # Two scripts for a master process under systemd, which need socat and bash.
  rm -f "$STAGE$PREFIX"/sbin/haproxy-dump-certs "$STAGE$PREFIX"/sbin/haproxy-reload
  install -d "$STAGE$PREFIX/share/haproxy/examples"
  install -m644 "$S"/examples/*.cfg "$STAGE$PREFIX/share/haproxy/examples/"
  install -Dm644 "$S/LICENSE" "$STAGE$PREFIX/share/licenses/haproxy/LICENSE"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- haproxy: a TCP and HTTP proxy and load balancer (HTTP/1, 2 and 3, TLS, health checks, stick tables, Lua, a statistics page). 3.4 is the newest long-term support branch.
- The Makefile builds in the source tree: build in a copy.
- TARGET=generic with what QNX has. poll() is the poller: QNX's epoll emulation lacks EPOLLET and EPOLLRDHUP. No CPU binding (USE_CPU_AFFINITY), which is written for other systems; patch 0001 still starts a thread for each CPU. -fwrapv is what haproxy's code relies on; its Makefile tests for it in a way qcc does not answer.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH haproxy`.

### 5. What it installs

34 files under `/usr/local`, 1 programs.

```
/usr/local/sbin/haproxy
```

The complete list is `stage/<arch>/.manifest/haproxy` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa haproxy
ls dists/8.0/*/ | grep '^haproxy-'
```

This writes `haproxy-<ver>-r0.tar.gz` (run time) and `haproxy-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add haproxy
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/haproxy-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/haproxy-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_haproxy`](../../tests/src/) links haproxy the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-haproxy`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-haproxy
/usr/local/bin/qnx-port-tests/test_haproxy
```

```
== haproxy ==
  ok   ...
PASS haproxy
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_haproxy` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_haproxy`](../../tests/src/) -- a program linked against haproxy the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version 3.4.11
   - feature …
   - a wrong configuration: refused, line named
   - haproxy -c accepts the configuration
   - TLS in, answer 200
   - two requests: both servers
   - header added
   - PCRE2 rule: 403
   - Lua service: 5050

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | haproxy 3.4.11-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/haproxy-3.4.11-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | haproxy 3.4.11-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/haproxy-3.4.11-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | haproxy 3.4.11-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/haproxy-3.4.11-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | haproxy 3.4.11-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/haproxy-3.4.11-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.4.11**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add haproxy=<version>`), sources in `ported/haproxy/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates haproxy`; port one with `scripts/port-update haproxy`.

<details><summary>recipe.sh</summary>

```bash
# haproxy: a TCP and HTTP proxy and load balancer (HTTP/1, 2 and 3, TLS,
# health checks, stick tables, Lua, a statistics page). 3.4 is the newest
# long-term support branch.
VERSION=3.4.11
TARBALL=https://www.haproxy.org/download/3.4/src/haproxy-3.4.11.tar.gz
SHA256=1aa2b702e4a8a9ee59840cfc93ee267df0184b8d8405807c54795ef91972efb7
DEPS="openssl pcre2 lua libxcrypt"
BUILDSYS=custom
# The Makefile builds in the source tree: build in a copy.
do_configure() { cp -a "$S/." "$B/"; }
# TARGET=generic with what QNX has. poll() is the poller: QNX's epoll emulation
# lacks EPOLLET and EPOLLRDHUP. No CPU binding (USE_CPU_AFFINITY), which is
# written for other systems; patch 0001 still starts a thread for each CPU.
# -fwrapv is what haproxy's code relies on; its Makefile tests for it in a way
# qcc does not answer.
HAPROXY_MAKE=( TARGET=generic IGNOREGIT=1 V=1
  CC="qcc -V$QCC_TARGET" ARCH_FLAGS=
  CFLAGS="-fwrapv -D_QNX_SOURCE -I$STAGE_SYSROOT$PREFIX/include $QNX_PREFIX_MAP_FLAGS"
  LDFLAGS="-L$STAGE_SYSROOT$PREFIX/lib -Wl,-rpath-link,$STAGE_SYSROOT$PREFIX/lib"
  ADDLIB="-lsocket -lm" THREAD_LDFLAGS=
  USE_THREAD=1 USE_GETADDRINFO=1 USE_ACCEPT4=1 USE_LIBCRYPT=1 USE_CRYPT_H=1
  USE_OPENSSL=1 USE_QUIC=1 USE_PROMEX=1
  USE_PCRE2=1 PCRE2_CONFIG=false PCRE2DIR="$STAGE_SYSROOT$PREFIX"
  USE_LUA=1 LUA_INC="$STAGE_SYSROOT$PREFIX/include/lua5.5" LUA_LIB="$STAGE_SYSROOT$PREFIX/lib" LUA_LIB_NAME=lua5.5 )
do_build() { make -k -C "$B" -j"$(nproc)" "${HAPROXY_MAKE[@]}"; }
do_install() {
  make -C "$B" "${HAPROXY_MAKE[@]}" DESTDIR="$STAGE" PREFIX="$PREFIX" DOCDIR="$PREFIX/share/doc/haproxy" install
  # Two scripts for a master process under systemd, which need socat and bash.
  rm -f "$STAGE$PREFIX"/sbin/haproxy-dump-certs "$STAGE$PREFIX"/sbin/haproxy-reload
  install -d "$STAGE$PREFIX/share/haproxy/examples"
  install -m644 "$S"/examples/*.cfg "$STAGE$PREFIX/share/haproxy/examples/"
  install -Dm644 "$S/LICENSE" "$STAGE$PREFIX/share/licenses/haproxy/LICENSE"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
