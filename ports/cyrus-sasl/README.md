# cyrus-sasl 2.1.28

> Cyrus SASL authentication library with its mechanism plugins and saslauthd

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/cyrusimap/cyrus-sasl/releases/download/cyrus-sasl-2.1.28/cyrus-sasl-2.1.28.tar.gz |
| SHA-256 | `7ccfc6abd01ed67c1a0924b353e526f1b766b21f42d4562ee635a8ebfc5bb38c` |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | [`openssl`](../openssl/) [`gdbm`](../gdbm/) [`libxcrypt`](../libxcrypt/) |
| Run-time dependencies | [`gdbm`](../gdbm/) [`libxcrypt`](../libxcrypt/) [`openssl`](../openssl/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_cyrus_sasl`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `cyrus-sasl` (programs, shared libraries, run-time data) and `cyrus-sasl-dev` (headers, pkg-config/CMake files, static libraries; needs `cyrus-sasl`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`cyrus-sasl`](https://openqnx.github.io/oss/package/x86_64/cyrus-sasl.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/cyrus-sasl.html)) · [`cyrus-sasl-dev`](https://openqnx.github.io/oss/package/x86_64/cyrus-sasl-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/cyrus-sasl-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add cyrus-sasl` (dependencies come along); one version: `apk add cyrus-sasl=<version>` | `apk del cyrus-sasl` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install cyrus-sasl` (dependencies first) | `oss-get remove cyrus-sasl` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`cyrus-sasl-dev` the same way, by its own name (`apk add cyrus-sasl-dev`, `oss-get install cyrus-sasl-dev`, by hand with its own file and list `cyrus-sasl-dev.list`); remove it before `cyrus-sasl`, which it needs.

```sh
# on the QNX target, as root
apk add cyrus-sasl cyrus-sasl-dev
apk add qnx-test-cyrus-sasl && /usr/local/bin/qnx-port-tests/test_cyrus_sasl    # its on-target test, from tests-8.0.6-<arch>
apk del cyrus-sasl cyrus-sasl-dev qnx-test-cyrus-sasl
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/cyrus-sasl.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/cyrus-sasl.list
rm var/lib/manual/cyrus-sasl.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild cyrus-sasl` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild openssl gdbm libxcrypt
```

### 2. Get the upstream source

```bash
URL=https://github.com/cyrusimap/cyrus-sasl/releases/download/cyrus-sasl-2.1.28/cyrus-sasl-2.1.28.tar.gz
mkdir -p dist src/cyrus-sasl
curl -fL -o dist/$(basename $URL) $URL
echo "7ccfc6abd01ed67c1a0924b353e526f1b766b21f42d4562ee635a8ebfc5bb38c  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/cyrus-sasl --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/cyrus-sasl; B=build/$QNX_ARCH/cyrus-sasl; mkdir -p $B
```

```bash
do_build() {
  make -C "$B/include" CPPFLAGS= md5global.h && make -C "$B" -j"$(nproc)"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- cyrus-sasl: Cyrus SASL, the Simple Authentication and Security Layer library (RFC 4422) that mail, LDAP and XMPP servers and clients use to authenticate: libsasl2, its mechanism plugins in lib/sasl2, the sasldb tools (saslpasswd2, sasldblistusers2, pluginviewer) and the saslauthd daemon.
- Mechanisms: PLAIN, LOGIN, ANONYMOUS, CRAM-MD5, DIGEST-MD5, SCRAM-SHA-1/256, OTP -- the hashes and ciphers from this workspace's OpenSSL (the staging tree comes before the SDP, whose OpenSSL is 3.0). Off: GSSAPI/GS2 (no Kerberos here), SRP and NTLM (upstream marks them experimental/unsupported), the SQL auxprop and LDAPDB (LDAPDB would need openldap, which itself builds against this library). sasldb (the user database of saslpasswd2 and the sasldb auxprop): gdbm. lmdb would also do, but on QNX an LMDB file is as large as its map from the start (ports/lmdb, patch 0001); gdbm grows with its contents. Plugins: libsasl2 loads every lib/sasl2/*.so with dlopen() (the .la files are not installed; it reads the .so names directly). crypt() (PLAIN against /etc/passwd-style hashes, saslauthd's shadow and getpwent mechanisms) is not in QNX's libc (only the SDP's static liblogin.a): libxcrypt's libcrypt (docs/porting-hazards.md 143). saslauthd: built, with its getpwent, shadow (getspnam in QNX's libc), rimap and httpform mechanisms; without PAM -- QNX's PAM headers come with the SDP, and linking its libpam would make the daemon depend on the SDP's configuration -- and without Kerberos. Its socket directory is under the prefix, which is writable on a target ($PREFIX/var/state/saslauthd). The sample client/server programs are not built (demo code). The configure check "underscore before symbols" links a program and runs the build machine's nm over it; QNX ELF symbols have no underscore: answered. andrew_cv_runpath_switch=none: configure adds -Wl,-rpath,<dir> for each library directory it is given, which would put build paths into binaries.
- include/makemd5 is a generator run on the build machine (it writes md5global.h): built with the build machine's compiler, but the Makefile also hands it the target CPPFLAGS (the QNX headers): built first without them.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH cyrus-sasl`.

### 5. What it installs

79 files under `/usr/local`: 2 shared-library entries, 5 programs, 7 headers.

```
/usr/local/lib/libsasl2.so
/usr/local/lib/libsasl2.so.3
/usr/local/sbin/pluginviewer
/usr/local/sbin/saslauthd
/usr/local/sbin/sasldblistusers2
/usr/local/sbin/saslpasswd2
/usr/local/sbin/testsaslauthd
```

The complete list is `stage/<arch>/.manifest/cyrus-sasl` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa cyrus-sasl
ls dists/8.0/*/ | grep '^cyrus-sasl-'
```

This writes `cyrus-sasl-<ver>-r0.tar.gz` (run time) and `cyrus-sasl-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add cyrus-sasl
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/cyrus-sasl-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/cyrus-sasl-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_cyrus_sasl`](../../tests/src/) links cyrus-sasl the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-cyrus-sasl`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-cyrus-sasl
/usr/local/bin/qnx-port-tests/test_cyrus_sasl
```

```
== cyrus-sasl ==
  ok   ...
PASS cyrus-sasl
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_cyrus_sasl` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_cyrus_sasl`](../../tests/src/) -- a program linked against cyrus-sasl the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - sasl_version_info 2.1.28 or later
   - sasl_encode64 known answer
   - sasl_decode64 known answer
   - sasl_server_init
   - sasl_client_init
   - plugins loaded: PLAIN LOGIN SCRAM DIGEST-MD5 CRAM-MD5 ANONYMOUS
   - sasl_server_new
   - sasl_setpass stores the user in sasldb (gdbm)
   - sasldb file written
   - PLAIN: wrong password refused (SASL_BADAUTH)
   - SCRAM-SHA-256: wrong password refused

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cyrus-sasl 2.1.28-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/cyrus-sasl-2.1.28-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cyrus-sasl 2.1.28-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/cyrus-sasl-2.1.28-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cyrus-sasl 2.1.28-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/cyrus-sasl-2.1.28-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cyrus-sasl 2.1.28-r1 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/cyrus-sasl-2.1.28-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.1.28**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add cyrus-sasl=<version>`), sources in `ported/cyrus-sasl/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates cyrus-sasl`; port one with `scripts/port-update cyrus-sasl`.

<details><summary>recipe.sh</summary>

```bash
# cyrus-sasl: Cyrus SASL, the Simple Authentication and Security Layer library
# (RFC 4422) that mail, LDAP and XMPP servers and clients use to authenticate:
# libsasl2, its mechanism plugins in lib/sasl2, the sasldb tools
# (saslpasswd2, sasldblistusers2, pluginviewer) and the saslauthd daemon.
VERSION=2.1.28
TARBALL=https://github.com/cyrusimap/cyrus-sasl/releases/download/cyrus-sasl-2.1.28/cyrus-sasl-2.1.28.tar.gz
SHA256=7ccfc6abd01ed67c1a0924b353e526f1b766b21f42d4562ee635a8ebfc5bb38c
DEPS="openssl gdbm libxcrypt"
BUILDSYS=autotools
# Mechanisms: PLAIN, LOGIN, ANONYMOUS, CRAM-MD5, DIGEST-MD5, SCRAM-SHA-1/256,
# OTP -- the hashes and ciphers from this workspace's OpenSSL (the staging
# tree comes before the SDP, whose OpenSSL is 3.0).
# Off: GSSAPI/GS2 (no Kerberos here), SRP and NTLM (upstream marks them
# experimental/unsupported), the SQL auxprop and LDAPDB (LDAPDB would need
# openldap, which itself builds against this library).
# sasldb (the user database of saslpasswd2 and the sasldb auxprop): gdbm.
# lmdb would also do, but on QNX an LMDB file is as large as its map from the
# start (ports/lmdb, patch 0001); gdbm grows with its contents.
# Plugins: libsasl2 loads every lib/sasl2/*.so with dlopen() (the .la files
# are not installed; it reads the .so names directly).
# crypt() (PLAIN against /etc/passwd-style hashes, saslauthd's shadow and
# getpwent mechanisms) is not in QNX's libc (only the SDP's static liblogin.a):
# libxcrypt's libcrypt (docs/porting-hazards.md 143).
# saslauthd: built, with its getpwent, shadow (getspnam in QNX's libc),
# rimap and httpform mechanisms; without PAM -- QNX's PAM headers come with
# the SDP, and linking its libpam would make the daemon depend on the SDP's
# configuration -- and without Kerberos. Its socket directory is under the
# prefix, which is writable on a target ($PREFIX/var/state/saslauthd).
# The sample client/server programs are not built (demo code).
# The configure check "underscore before symbols" links a program and runs
# the build machine's nm over it; QNX ELF symbols have no underscore: answered.
# andrew_cv_runpath_switch=none: configure adds -Wl,-rpath,<dir> for each
# library directory it is given, which would put build paths into binaries.
CONF_ENV=( sasl_cv_uscore=no andrew_cv_runpath_switch=none )
# include/makemd5 is a generator run on the build machine (it writes
# md5global.h): built with the build machine's compiler, but the Makefile also
# hands it the target CPPFLAGS (the QNX headers): built first without them.
do_build() {
  make -C "$B/include" CPPFLAGS= md5global.h && make -C "$B" -j"$(nproc)"
}
CONF_ARGS_EXTRA=( --enable-shared --disable-static
                  --with-openssl=yes
                  --enable-plain --enable-login --enable-anon --enable-cram
                  --enable-digest --enable-scram --enable-otp
                  --disable-gssapi --disable-srp --disable-ntlm --disable-passdss
                  --disable-krb4 --disable-sql --disable-ldapdb --without-ldap
                  --with-dblib=gdbm --with-dbpath="$PREFIX/etc/sasldb2"
                  --with-plugindir="$PREFIX/lib/sasl2" --with-configdir="$PREFIX/lib/sasl2:$PREFIX/etc/sasl2"
                  --with-saslauthd="$PREFIX/var/state/saslauthd" --without-pam
                  --with-devrandom=/dev/urandom
                  --disable-sample --disable-macos-framework )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
