# stunnel 5.83

> stunnel: TLS tunnel for programs without TLS of their own

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://www.stunnel.org/downloads/stunnel-5.83.tar.gz |
| SHA-256 | `986a39247ba6531a2c5c460cd2f74beb15160e8f3ce452c37ba3622444701ff2` |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | [`openssl`](../openssl/) |
| Run-time dependencies | [`openssl`](../openssl/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_stunnel`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `stunnel` (programs, shared libraries, run-time data) and `stunnel-dev` (headers, pkg-config/CMake files, static libraries; needs `stunnel`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`stunnel`](https://openqnx.github.io/oss/package/x86_64/stunnel.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/stunnel.html)) · [`stunnel-dev`](https://openqnx.github.io/oss/package/x86_64/stunnel-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/stunnel-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add stunnel` (dependencies come along); one version: `apk add stunnel=<version>` | `apk del stunnel` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install stunnel` (dependencies first) | `oss-get remove stunnel` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`stunnel-dev` the same way, by its own name (`apk add stunnel-dev`, `oss-get install stunnel-dev`, by hand with its own file and list `stunnel-dev.list`); remove it before `stunnel`, which it needs.

```sh
# on the QNX target, as root
apk add stunnel stunnel-dev
apk add qnx-test-stunnel && /usr/local/bin/qnx-port-tests/test_stunnel    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del stunnel stunnel-dev qnx-test-stunnel
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/stunnel.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/stunnel.list
rm var/lib/manual/stunnel.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild stunnel` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (1 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild openssl
```

### 2. Get the upstream source

```bash
URL=https://www.stunnel.org/downloads/stunnel-5.83.tar.gz
mkdir -p dist src/stunnel
curl -fL -o dist/$(basename $URL) $URL
echo "986a39247ba6531a2c5c460cd2f74beb15160e8f3ce452c37ba3622444701ff2  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/stunnel --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/stunnel < ports/stunnel/patches/0001-connect-poll-again.patch
```

**[`0001-connect-poll-again.patch`](patches/0001-connect-poll-again.patch)** — Wait again when poll() returns before a connection is made.

> s_connect() waits with poll() for a non-blocking connect(). On QNX poll() now
> and then returns for a socket that is still connecting, with neither an error
> nor POLLOUT set. stunnel took that for an internal error and dropped the
> connection ("s_poll_wait: internal error", "No more addresses to connect"),
> although it was made a moment later. Poll again, for at most ten seconds.

Touches: `src/network.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/stunnel; B=build/$QNX_ARCH/stunnel; mkdir -p $B
```

```bash
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  # Start files of init systems QNX does not have, and a packaging file.
  rm -f "$STAGE$PREFIX"/share/doc/stunnel/examples/stunnel.{init,service,rh.init,spec}
  install -Dm644 "$S/tools/stunnel.bash" "$STAGE$PREFIX/share/bash-completion/completions/stunnel"
  install -Dm644 "$S/COPYING.md" "$STAGE$PREFIX/share/licenses/stunnel/COPYING.md"
  install -Dm644 "$S/COPYRIGHT.md" "$STAGE$PREFIX/share/licenses/stunnel/COPYRIGHT.md"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- stunnel: TLS for programs that have none. It takes connections on one side in the clear and on the other in TLS ("client = yes" for the way out, a certificate for the way in), with certificate checking, SNI, PSK and OCSP.
- The TLS library is found in the staging tree; SSLDIR is only used for -I and -L. It is not compiled in: the certificates a service trusts are named in its configuration (CAfile, CApath). No mimalloc: stunnel takes that allocator whenever it finds one.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH stunnel`.

### 5. What it installs

29 files under `/usr/local`, 2 programs.

```
/usr/local/bin/stunnel
/usr/local/bin/stunnel3
```

The complete list is `stage/<arch>/.manifest/stunnel` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa stunnel
ls dists/8.0/*/ | grep '^stunnel-'
```

This writes `stunnel-<ver>-r0.tar.gz` (run time) and `stunnel-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add stunnel
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/stunnel-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/stunnel-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_stunnel`](../../tests/src/) links stunnel the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-stunnel`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-stunnel
/usr/local/bin/qnx-port-tests/test_stunnel
```

```
== stunnel ==
  ok   ...
PASS stunnel
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_stunnel` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_stunnel`](../../tests/src/) -- a program linked against stunnel the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - three services start
   - TLS in, clear, TLS out, program: its line comes back
   - the certificate is the one made here
   - client = yes checked the server's certificate
   - another authority: refused

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | stunnel 5.83-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/stunnel-5.83-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | stunnel 5.83-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/stunnel-5.83-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | stunnel 5.83-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/stunnel-5.83-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | stunnel 5.83-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/stunnel-5.83-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | stunnel 5.83-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/stunnel-5.83-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | stunnel 5.83-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/stunnel-5.83-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.83**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add stunnel=<version>`), sources in `ported/stunnel/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates stunnel`; port one with `scripts/port-update stunnel`.

<details><summary>recipe.sh</summary>

```bash
# stunnel: TLS for programs that have none. It takes connections on one side
# in the clear and on the other in TLS ("client = yes" for the way out, a
# certificate for the way in), with certificate checking, SNI, PSK and OCSP.
VERSION=5.83
TARBALL=https://www.stunnel.org/downloads/stunnel-5.83.tar.gz
SHA256=986a39247ba6531a2c5c460cd2f74beb15160e8f3ce452c37ba3622444701ff2
DEPS="openssl"
BUILDSYS=autotools
# The TLS library is found in the staging tree; SSLDIR is only used for -I and
# -L. It is not compiled in: the certificates a service trusts are named in
# its configuration (CAfile, CApath).
# No mimalloc: stunnel takes that allocator whenever it finds one.
CONF_ENV=( ac_cv_header_mimalloc_h=no ac_cv_search_mi_malloc=no )
CONF_ARGS_EXTRA=( --with-ssl="$STAGE$PREFIX" --with-threads=pthread
  --sysconfdir=/usr/local/etc --localstatedir=/usr/local/var
  --disable-libwrap --disable-systemd --disable-static
  # The OpenSSL of these ports has no FIPS provider.
  --disable-fips )
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  # Start files of init systems QNX does not have, and a packaging file.
  rm -f "$STAGE$PREFIX"/share/doc/stunnel/examples/stunnel.{init,service,rh.init,spec}
  install -Dm644 "$S/tools/stunnel.bash" "$STAGE$PREFIX/share/bash-completion/completions/stunnel"
  install -Dm644 "$S/COPYING.md" "$STAGE$PREFIX/share/licenses/stunnel/COPYING.md"
  install -Dm644 "$S/COPYRIGHT.md" "$STAGE$PREFIX/share/licenses/stunnel/COPYRIGHT.md"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
