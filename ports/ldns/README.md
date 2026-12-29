# ldns 1.9.2

> DNS library with DNSSEC and DANE support, the drill query tool and the ldns-* zone and key tools

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://nlnetlabs.nl/downloads/ldns/ldns-1.9.2.tar.gz |
| SHA-256 | `b524fa21994b6e834200ceb8c27f1b84bda5982fe35706f058196c079db94d5d` |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | [`openssl`](../openssl/) [`libpcap`](../libpcap/) |
| Run-time dependencies | [`libpcap`](../libpcap/) [`openssl`](../openssl/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_ldns`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `ldns` (programs, shared libraries, run-time data) and `ldns-dev` (headers, pkg-config/CMake files, static libraries; needs `ldns`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`ldns`](https://openqnx.github.io/oss/package/x86_64/ldns.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ldns.html)) · [`ldns-dev`](https://openqnx.github.io/oss/package/x86_64/ldns-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ldns-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add ldns` (dependencies come along); one version: `apk add ldns=<version>` | `apk del ldns` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install ldns` (dependencies first) | `oss-get remove ldns` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`ldns-dev` the same way, by its own name (`apk add ldns-dev`, `oss-get install ldns-dev`, by hand with its own file and list `ldns-dev.list`); remove it before `ldns`, which it needs.

```sh
# on the QNX target, as root
apk add ldns ldns-dev
apk add qnx-test-ldns && /usr/local/bin/qnx-port-tests/test_ldns    # its on-target test, from tests-8.0.6-<arch>-l
apk del ldns ldns-dev qnx-test-ldns
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/ldns.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/ldns.list
rm var/lib/manual/ldns.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild ldns` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (2 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild openssl libpcap
```

### 2. Get the upstream source

```bash
URL=https://nlnetlabs.nl/downloads/ldns/ldns-1.9.2.tar.gz
mkdir -p dist src/ldns
curl -fL -o dist/$(basename $URL) $URL
echo "b524fa21994b6e834200ceb8c27f1b84bda5982fe35706f058196c079db94d5d  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/ldns --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/ldns && cd build/$QNX_ARCH/ldns
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
cv_prog_cc_flag_xc99=no \
$OLDPWD/src/ldns/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --with-ssl="$STAGE$PREFIX" \
    --with-drill \
    --with-examples \
    --enable-shared \
    --disable-static \
    --disable-gost \
    --disable-rpath \
    --without-pyldns \
    --without-p5-dns-ldns \
    --with-trust-anchor="$PREFIX/share/dnssec-root/trusted-key.key" \
    --with-ca-file="$PREFIX/ssl/cert.pem"
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- ldns: NLnet Labs' DNS library (libldns: build, parse and print DNS packets, resource records and zones; DNSSEC signing and validation; DANE), with drill -- a dig-like query tool that can trace and validate a DNSSEC chain of trust -- and the ldns-* tools (ldns-keygen, ldns-signzone, ldns-verify-zone, ldns-read-zone, ldns-key2ds, ldns-dane, ldns-testns, ldns-update, ...).
- openssl: all DNSSEC and DANE cryptography. libpcap: ldns-dpa (statistics over the DNS packets of a capture file); the port's libpcap is found before the older static one in the SDP.
- Read at run time when asked for: the root trust anchor (drill -S/-T/-D, ldns-verify-zone) and the CA bundle (ldns-dane).
- --with-drill --with-examples: the tools are separate build targets that upstream leaves off by default. --disable-gost: GOST signatures (algorithm 12) need the OpenSSL gost engine; this workspace's OpenSSL has no engines, and in a cross build configure cannot run its "does GOST work" program. --disable-rpath: no -R/-rpath with the staging directory in the binaries. The Python and Perl bindings are not built. drill -S/-T/-D and ldns-dane read the DNSSEC root trust anchor: the default is the file the dnssec-root component installs (drill -k names another). ldns-dane's default CA bundle is the ca-certificates component's. configure probes the Sun compiler flag -xc99; qcc accepts it but reads it as "-x c99" (input language), and every later link test then fails -- which surfaces as "OpenSSL ... version 0.9.7 or higher is required".

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH ldns`.

### 5. What it installs

560 files under `/usr/local`: 2 shared-library entries, 27 programs, 33 headers.

```
/usr/local/lib/libldns.so
/usr/local/lib/libldns.so.12
/usr/local/bin/drill
/usr/local/bin/ldns-chaos
/usr/local/bin/ldns-compare-zones
/usr/local/bin/ldns-config
/usr/local/bin/ldns-dane
/usr/local/bin/ldns-dpa
/usr/local/bin/ldns-gen-zone
/usr/local/bin/ldns-key2ds
/usr/local/bin/ldns-keyfetcher
/usr/local/bin/ldns-keygen
/usr/local/bin/ldns-mx
/usr/local/bin/ldns-notify
/usr/local/bin/ldns-nsec3-hash
/usr/local/bin/ldns-read-zone
...
```

The complete list is `stage/<arch>/.manifest/ldns` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa ldns
ls dists/8.0/*/ | grep '^ldns-'
```

This writes `ldns-<ver>-r0.tar.gz` (run time) and `ldns-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add ldns
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/ldns-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/ldns-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_ldns`](../../tests/src/) links ldns the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-ldns`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-ldns
/usr/local/bin/qnx-port-tests/test_ldns
```

```
== ldns ==
  ok   ...
PASS ldns
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_ldns` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_ldns`](../../tests/src/) -- a program linked against ldns the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - ldns_version() is 1.9.2
   - A record: owner, TTL 3600, type A, class IN, one rdata field
   - A record: rdata 192.0.2.1
   - relative names take the origin: mail.example.test. MX 5 mx.example.test.
   - an A record with the address 300.1.2.3 is refused
   - type and class names: NSEC3PARAM, CH
   - a.WWW.Example.Test. has 4 labels
   - its parent is WWW.Example.Test.
   - names compare without regard to case
   - a.www.example.test. is a subdomain of example.test., not the reverse
   - canonical order: example.test. < a.b.example.test. < z.example.test.
   - query to wire: id 0x1234, RD, 1 question, the 34 expected bytes
   - the wire form parses back to the same query
   - ldns_pkt_query_new_frm_str
   - hand-written response parses: id 0xabcd, QR, AA, NOERROR, 1 answer
   - the compressed answer name expands: www.example.test. 3600 IN A 192.0.2.80
   - a truncated response is refused
   - mkdtemp
   - zone file: SOA and 6 other records
   - zone file: SOA serial 2026122701
   - zone file: mail.example.test. 600 IN MX 10 www.example.test. ($ORIGIN applied, own TTL kept)
   - RFC 4509 example key: key tag 60485
   - RFC 4509: SHA-1 DS 2bb183af...1a292118
   - RFC 4509: SHA-256 DS d4b7d520...469da50a
   - RFC 8080 Ed25519 example: key tag 3613
   - ... and 15 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ldns 1.9.2-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/ldns-1.9.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ldns 1.9.2-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/ldns-1.9.2-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.9.2**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add ldns=<version>`), sources in `ported/ldns/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates ldns`; port one with `scripts/port-update ldns`.

<details><summary>recipe.sh</summary>

```bash
# ldns: NLnet Labs' DNS library (libldns: build, parse and print DNS packets,
# resource records and zones; DNSSEC signing and validation; DANE), with drill
# -- a dig-like query tool that can trace and validate a DNSSEC chain of
# trust -- and the ldns-* tools (ldns-keygen, ldns-signzone, ldns-verify-zone,
# ldns-read-zone, ldns-key2ds, ldns-dane, ldns-testns, ldns-update, ...).
VERSION=1.9.2
TARBALL=https://nlnetlabs.nl/downloads/ldns/ldns-1.9.2.tar.gz
SHA256=b524fa21994b6e834200ceb8c27f1b84bda5982fe35706f058196c079db94d5d
# openssl: all DNSSEC and DANE cryptography. libpcap: ldns-dpa (statistics
# over the DNS packets of a capture file); the port's libpcap is found before
# the older static one in the SDP.
DEPS="openssl libpcap"
# Read at run time when asked for: the root trust anchor (drill -S/-T/-D,
# ldns-verify-zone) and the CA bundle (ldns-dane).
RUNTIME_DEPS="dnssec-root ca-certificates"
BUILDSYS=autotools
# --with-drill --with-examples: the tools are separate build targets that
# upstream leaves off by default.
# --disable-gost: GOST signatures (algorithm 12) need the OpenSSL gost engine;
# this workspace's OpenSSL has no engines, and in a cross build configure
# cannot run its "does GOST work" program.
# --disable-rpath: no -R/-rpath with the staging directory in the binaries.
# The Python and Perl bindings are not built.
# drill -S/-T/-D and ldns-dane read the DNSSEC root trust anchor: the default
# is the file the dnssec-root component installs (drill -k names another).
# ldns-dane's default CA bundle is the ca-certificates component's.
# configure probes the Sun compiler flag -xc99; qcc accepts it but reads it as
# "-x c99" (input language), and every later link test then fails -- which
# surfaces as "OpenSSL ... version 0.9.7 or higher is required".
CONF_ENV=( cv_prog_cc_flag_xc99=no )
CONF_ARGS_EXTRA=( --with-ssl="$STAGE$PREFIX" --with-drill --with-examples
                  --enable-shared --disable-static --disable-gost --disable-rpath
                  --without-pyldns --without-p5-dns-ldns
                  --with-trust-anchor="$PREFIX/share/dnssec-root/trusted-key.key"
                  --with-ca-file="$PREFIX/ssl/cert.pem" )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
