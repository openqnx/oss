# krb5 1.22.5

> MIT Kerberos 5: Kerberos and GSS-API libraries, client tools (kinit, klist, kvno, ktutil, kadmin) and the KDC

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://kerberos.org/dist/krb5/1.22/krb5-1.22.5.tar.gz |
| SHA-256 | `b46a99a5e56ea8f027e9315dd0a149f37b72257d56c61d415d6293d43674f43d` |
| Build system | GNU Autotools |
| QNX patches | 3 |
| Build dependencies | [`openssl`](../openssl/) [`e2fsprogs`](../e2fsprogs/) |
| Run-time dependencies | [`e2fsprogs`](../e2fsprogs/) [`openssl`](../openssl/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_krb5`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `krb5` (programs, shared libraries, run-time data) and `krb5-dev` (headers, pkg-config/CMake files, static libraries; needs `krb5`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`krb5`](https://openqnx.github.io/oss/package/x86_64/krb5.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/krb5.html)) · [`krb5-dev`](https://openqnx.github.io/oss/package/x86_64/krb5-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/krb5-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add krb5` (dependencies come along); one version: `apk add krb5=<version>` | `apk del krb5` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install krb5` (dependencies first) | `oss-get remove krb5` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`krb5-dev` the same way, by its own name (`apk add krb5-dev`, `oss-get install krb5-dev`, by hand with its own file and list `krb5-dev.list`); remove it before `krb5`, which it needs.

```sh
# on the QNX target, as root
apk add krb5 krb5-dev
apk add qnx-test-krb5 && /usr/local/bin/qnx-port-tests/test_krb5    # its on-target test, from tests-8.0.6-<arch>
apk del krb5 krb5-dev qnx-test-krb5
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/krb5.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/krb5.list
rm var/lib/manual/krb5.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild krb5` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (21 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild openssl e2fsprogs
```

<details><summary>Full build chain (21)</summary>

[`bzip2`](../bzip2/) [`e2fsprogs`](../e2fsprogs/) [`expat`](../expat/) [`file`](../file/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libarchive`](../libarchive/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`libuuid`](../libuuid/) [`libxml2`](../libxml2/) [`lz4`](../lz4/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://kerberos.org/dist/krb5/1.22/krb5-1.22.5.tar.gz
mkdir -p dist src/krb5
curl -fL -o dist/$(basename $URL) $URL
echo "b46a99a5e56ea8f027e9315dd0a149f37b72257d56c61d415d6293d43674f43d  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/krb5 --strip-components=1
```

The project lives in the `src/` subdirectory of the repository.

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/krb5 < ports/krb5/patches/0001-qnx-shared-libraries.patch
patch -p1 -d src/krb5 < ports/krb5/patches/0002-aes-no-endian-h-on-qnx.patch
patch -p1 -d src/krb5 < ports/krb5/patches/0003-rpc-errno-h.patch
```

**[`0001-qnx-shared-libraries.patch`](patches/0001-qnx-shared-libraries.patch)** — Build shared libraries on QNX.

> config/shlib.conf lists, per operating system, how a shared library is
> linked; a system that is not in the list gets static libraries only, and
> then the GSS-API mechanism and the KDC database, preauthentication and
> authorization-data plugins (loaded with dlopen) cannot be built. QNX is an
> ELF system with the GNU linker: sonames, version scripts, -z nodelete and
> --no-undefined work as on Linux, so it takes the same settings.

Touches: `src/config/shlib.conf` · Upstream status: Pending

**[`0002-aes-no-endian-h-on-qnx.patch`](patches/0002-aes-no-endian-h-on-qnx.patch)** — builtin AES: do not include <endian.h> on QNX

> brg_endian.h includes <endian.h> and <byteswap.h> for every GCC target it
> does not know. QNX has neither header, and the build of the built-in AES
> stops there. Nothing from them is needed: the byte order is taken from the
> compiler's __BYTE_ORDER__ a few lines further down.

Touches: `src/lib/crypto/builtin/aes/brg_endian.h` · Upstream status: Pending

**[`0003-rpc-errno-h.patch`](patches/0003-rpc-errno-h.patch)** — rpc: include <errno.h>, not <sys/errno.h>

> Three files of the RPC library include <sys/errno.h>. QNX has only the
> standard <errno.h>, which is what the rest of the tree uses.

Touches: `src/lib/rpc/clnt_generic.c`, `src/lib/rpc/auth_gssapi.c`, `src/lib/rpc/bindresvport.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/krb5/src; B=build/$QNX_ARCH/krb5; mkdir -p $B
```

```bash
do_build() { _krb5_make -j"$(nproc)"; }
```

```bash
do_install() {
  _krb5_make DESTDIR="$STAGE" 'INSTALL_SETUID=$(INSTALL) -m 755' install || return 1
  # The KDC database directory starts empty, and packages leave out empty directories.
  local d
  for d in var/krb5kdc; do
    install -d "$STAGE$PREFIX/$d" && : > "$STAGE$PREFIX/$d/.keep" || return 1; done
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- krb5: MIT Kerberos 5 -- the Kerberos and GSS-API libraries (libkrb5, libgssapi_krb5, libk5crypto, libkadm5clnt/srv, libkdb5, libgssrpc), the client tools (kinit, klist, kdestroy, kpasswd, kvno, ktutil, kswitch, ksu, kadmin) and the servers (krb5kdc, kadmind, kpropd with kdb5_util, kadmin.local, kprop), with the PKINIT, SPAKE, OTP and encrypted-timestamp preauthentication plugins.
- The tarball holds doc/ and src/; configure is in src/.
- openssl: PKINIT (certificates), the TLS module (HTTPS KDC proxy) and SPAKE group arithmetic; the Kerberos ciphers themselves are krb5's own ("builtin" crypto, upstream's default). e2fsprogs: libcom_err and libss. krb5 carries its own copies of both, with the same header names, the same compile_et and mk_cmds programs and the same development links as the ones e2fsprogs installs, so only one component can provide them: the system copies are used, as Linux distributions do (--with-system-et --with-system-ss).
- patches/0001: config/shlib.conf has no entry for QNX, so only static libraries would be built (and none of the dlopen'ed plugins). --disable-rpath: no run path in programs and libraries (it would name the install prefix and be searched before LD_LIBRARY_PATH on QNX). --without-keyutils: the Linux kernel keyring ccache type. --without-lmdb: the KDC database is the default DB2 module (krb5's own Berkeley DB 1.85). --without-ldap: no LDAP KDC database backend. --without-libedit: kadmin and ktutil read their commands without line editing. --disable-aesni: the AES-NI assembler source is only assembled (with yasm) for Linux-style targets; said explicitly so that a build machine with yasm gives the same result. --disable-nls: no message catalogues (QNX has the "C" locale only). The built-in libverto (the event loop of krb5kdc and kadmind, with its own libev) is used: there is no libverto component.
- Answers for the checks configure can only make by running a program: constructor and destructor attributes work with QNX's GCC and loader; printf() takes positional arguments (the answer is reported only); the system libss works. compile_et is e2fsprogs' shell script: configure would test the one on PATH, but the one used is the staged copy (see _krb5_make), which produces the et_<name>_error_table symbols krb5 needs and has no --textdomain. getgroups() fills a gid_t array; the replay cache directory is /tmp (QNX has no /var/tmp).
- regcomp()/regexec() (auth_to_local rules, principal name globbing in kadmin, PKINIT certificate matching) are in QNX's libregex, not libc.
- The makefiles run "compile_et" and "mk_cmds" from PATH for the system com_err and ss. Both are shell scripts (awk and sed) in e2fsprogs: run the staged copies with their template directories, which the scripts otherwise look for under the install prefix on the build machine.
- ksu is installed set-user-ID root by upstream ("install -m 4755 -o root", which only root can do, and the makefile ignores the failure and installs nothing). The package carries it as an ordinary program: to use ksu, make it set-user-ID root on the target (chown root; chmod u+s).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH krb5`.

### 5. What it installs

152 files under `/usr/local`: 32 shared-library entries, 27 programs, 46 headers.

```
/usr/local/lib/libgssapi_krb5.so
/usr/local/lib/libgssapi_krb5.so.2
/usr/local/lib/libgssapi_krb5.so.2.2
/usr/local/lib/libgssrpc.so
/usr/local/lib/libgssrpc.so.4
/usr/local/lib/libgssrpc.so.4.2
/usr/local/lib/libk5crypto.so
/usr/local/lib/libk5crypto.so.3
/usr/local/lib/libk5crypto.so.3.1
/usr/local/lib/libkadm5clnt.so
/usr/local/lib/libkadm5clnt_mit.so
/usr/local/lib/libkadm5clnt_mit.so.12
/usr/local/lib/libkadm5clnt_mit.so.12.0
/usr/local/lib/libkadm5srv.so
/usr/local/lib/libkadm5srv_mit.so
/usr/local/lib/libkadm5srv_mit.so.12
...
```

The complete list is `stage/<arch>/.manifest/krb5` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa krb5
ls dists/8.0/*/ | grep '^krb5-'
```

This writes `krb5-<ver>-r0.tar.gz` (run time) and `krb5-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add krb5
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/krb5-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/krb5-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_krb5`](../../tests/src/) links krb5 the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-krb5`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-krb5
/usr/local/bin/qnx-port-tests/test_krb5
```

```
== krb5 ==
  ok   ...
PASS krb5
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_krb5` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_krb5`](../../tests/src/) -- a program linked against krb5 the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - mkdtemp
   - krb5_init_context with a configuration file of our own
   - default realm from the file: QNX.TEST
   - alice/admin@EXAMPLE.TEST: 2 components, realm EXAMPLE.TEST, type NT-PRINCIPAL
   - unparse gives the text back
   - unparse without the realm: alice/admin
   - \"bob\" takes the default realm: bob@QNX.TEST
   - alice/admin and bob differ
   - an escaped slash stays in its component: \"a/b\", \"c\"
   - krb5_build_principal(EXAMPLE.TEST, alice, admin) equals the parsed one
   - \"a@b@c\" is refused
   - aes256-cts-hmac-sha1-96 is enctype 18
   - enctype 19 is aes128-cts-hmac-sha256-128
   - enctype 18 is valid, 9999 is not
   - deltat \"1d2h\" is 93600 seconds
   - error text of KRB5_KT_NOTFOUND mentions \"not found\"
   - string-to-key with an iteration count of 1 is refused
   - MEMORY ccache: initialized for alice@QNX.TEST, default principal reads back
   - MEMORY ccache: a credential for host/box.qnx.test stored and retrieved
   - GSS-API: the Kerberos 5 mechanism is offered
   - GSS-API: its OID is 1.2.840.113554.1.2.2
   - GSS-API: host@box.example.test becomes the principal host/box.example.test@<realm>
   - kdb5_util create: realm database and stash file
   - kadmin.local: alice and host/box.qnx.test added, keytab written, both listed with krbtgt
   - krb5kdc started on 127.0.0.1 (\"commencing operation\")
   - ... and 9 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | krb5 1.22.5-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/krb5-1.22.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | krb5 1.22.5-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/krb5-1.22.5-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | krb5 1.22.5-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/krb5-1.22.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | krb5 1.22.5-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/krb5-1.22.5-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.22.5**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add krb5=<version>`), sources in `ported/krb5/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates krb5`; port one with `scripts/port-update krb5`.

<details><summary>recipe.sh</summary>

```bash
# krb5: MIT Kerberos 5 -- the Kerberos and GSS-API libraries (libkrb5,
# libgssapi_krb5, libk5crypto, libkadm5clnt/srv, libkdb5, libgssrpc), the
# client tools (kinit, klist, kdestroy, kpasswd, kvno, ktutil, kswitch, ksu,
# kadmin) and the servers (krb5kdc, kadmind, kpropd with kdb5_util,
# kadmin.local, kprop), with the PKINIT, SPAKE, OTP and encrypted-timestamp
# preauthentication plugins.
VERSION=1.22.5
TARBALL=https://kerberos.org/dist/krb5/1.22/krb5-1.22.5.tar.gz
SHA256=b46a99a5e56ea8f027e9315dd0a149f37b72257d56c61d415d6293d43674f43d
# The tarball holds doc/ and src/; configure is in src/.
SUBDIR=src
# openssl: PKINIT (certificates), the TLS module (HTTPS KDC proxy) and SPAKE
# group arithmetic; the Kerberos ciphers themselves are krb5's own ("builtin"
# crypto, upstream's default).
# e2fsprogs: libcom_err and libss. krb5 carries its own copies of both, with
# the same header names, the same compile_et and mk_cmds programs and the
# same development links as the ones e2fsprogs installs, so only one
# component can provide them: the system copies are used, as Linux
# distributions do (--with-system-et --with-system-ss).
DEPS="openssl e2fsprogs"
BUILDSYS=autotools
# patches/0001: config/shlib.conf has no entry for QNX, so only static
# libraries would be built (and none of the dlopen'ed plugins).
#
# --disable-rpath: no run path in programs and libraries (it would name the
# install prefix and be searched before LD_LIBRARY_PATH on QNX).
# --without-keyutils: the Linux kernel keyring ccache type. --without-lmdb:
# the KDC database is the default DB2 module (krb5's own Berkeley DB 1.85).
# --without-ldap: no LDAP KDC database backend. --without-libedit: kadmin
# and ktutil read their commands without line editing.
# --disable-aesni: the AES-NI assembler source is only assembled (with yasm)
# for Linux-style targets; said explicitly so that a build machine with yasm
# gives the same result.
# --disable-nls: no message catalogues (QNX has the "C" locale only).
# The built-in libverto (the event loop of krb5kdc and kadmind, with its own
# libev) is used: there is no libverto component.
CONF_ARGS_EXTRA=( --enable-shared --disable-static --disable-rpath --disable-nls
                  --with-system-et --with-system-ss
                  --with-crypto-impl=builtin --with-tls-impl=openssl
                  --without-keyutils --without-lmdb --without-ldap --without-libedit
                  --disable-aesni
                  --localstatedir="$PREFIX/var" --runstatedir=/var/run )
# Answers for the checks configure can only make by running a program:
# constructor and destructor attributes work with QNX's GCC and loader;
# printf() takes positional arguments (the answer is reported only); the
# system libss works.
# compile_et is e2fsprogs' shell script: configure would test the one on
# PATH, but the one used is the staged copy (see _krb5_make), which produces
# the et_<name>_error_table symbols krb5 needs and has no --textdomain.
# getgroups() fills a gid_t array; the replay cache directory is /tmp (QNX
# has no /var/tmp).
CONF_ENV=( krb5_cv_attr_constructor_destructor=yes,yes ac_cv_printf_positional=yes
           krb5_cv_system_ss_okay=yes
           ac_cv_prog_compile_et=compile_et krb5_cv_compile_et_useful=yes
           krb5_cv_compile_et_textdomain=no
           ac_cv_type_getgroups=gid_t krb5_cv_sys_rcdir=/tmp )
# regcomp()/regexec() (auth_to_local rules, principal name globbing in
# kadmin, PKINIT certificate matching) are in QNX's libregex, not libc.
LDFLAGS_APPEND="-lregex"
# The makefiles run "compile_et" and "mk_cmds" from PATH for the system
# com_err and ss. Both are shell scripts (awk and sed) in e2fsprogs: run the
# staged copies with their template directories, which the scripts otherwise
# look for under the install prefix on the build machine.
_krb5_make() {
  make -C "$B" \
    "COMPILE_ET-sys=env _ET_DIR_OVERRIDE=$STAGE_SYSROOT$PREFIX/share/et sh $STAGE_SYSROOT$PREFIX/bin/compile_et" \
    "MAKE_COMMANDS-sys=env _SS_DIR_OVERRIDE=$STAGE_SYSROOT$PREFIX/share/ss sh $STAGE_SYSROOT$PREFIX/bin/mk_cmds" \
    "$@"
}
do_build() { _krb5_make -j"$(nproc)"; }
# ksu is installed set-user-ID root by upstream ("install -m 4755 -o root",
# which only root can do, and the makefile ignores the failure and installs
# nothing). The package carries it as an ordinary program: to use ksu, make
# it set-user-ID root on the target (chown root; chmod u+s).
do_install() {
  _krb5_make DESTDIR="$STAGE" 'INSTALL_SETUID=$(INSTALL) -m 755' install || return 1
  # The KDC database directory starts empty, and packages leave out empty directories.
  local d
  for d in var/krb5kdc; do
    install -d "$STAGE$PREFIX/$d" && : > "$STAGE$PREFIX/$d/.keep" || return 1; done
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
