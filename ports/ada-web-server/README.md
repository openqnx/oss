# ada-web-server 26.0.0

> AWS, the Ada Web Server: HTTP, HTTPS and WebSocket library and tools

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | see recipe.sh |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`gnat-runtime`](../gnat-runtime/) [`gprbuild`](../gprbuild/) [`xmlada`](../xmlada/) [`libgpr`](../libgpr/) [`gnatcoll-core`](../gnatcoll-core/) [`openssl`](../openssl/) [`zlib`](../zlib/) |
| Run-time dependencies | [`gnat-runtime`](../gnat-runtime/) [`gnatcoll-core`](../gnatcoll-core/) [`openssl`](../openssl/) [`xmlada`](../xmlada/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_ada_web_server`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `ada-web-server` (programs, shared libraries, run-time data) and `ada-web-server-dev` (headers, pkg-config/CMake files, static libraries; needs `ada-web-server`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`ada-web-server`](https://openqnx.github.io/oss/package/x86_64/ada-web-server.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ada-web-server.html)) · [`ada-web-server-dev`](https://openqnx.github.io/oss/package/x86_64/ada-web-server-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ada-web-server-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add ada-web-server` (dependencies come along); one version: `apk add ada-web-server=<version>` | `apk del ada-web-server` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install ada-web-server` (dependencies first) | `oss-get remove ada-web-server` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`ada-web-server-dev` the same way, by its own name (`apk add ada-web-server-dev`, `oss-get install ada-web-server-dev`, by hand with its own file and list `ada-web-server-dev.list`); remove it before `ada-web-server`, which it needs.

```sh
# on the QNX target, as root
apk add ada-web-server ada-web-server-dev
apk add qnx-test-ada-web-server && /usr/local/bin/qnx-port-tests/test_ada_web_server    # its on-target test, from tests-8.0.6-<arch>
apk del ada-web-server ada-web-server-dev qnx-test-ada-web-server
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/ada-web-server.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/ada-web-server.list
rm var/lib/manual/ada-web-server.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild ada-web-server` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (7 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild gnat-runtime gprbuild xmlada libgpr gnatcoll-core openssl zlib
```

### 2. Get the upstream source

Fetched by the recipe's `do_fetch` hook:

```bash
do_fetch() {
  rm -rf "$SRCROOT" && mkdir -p "$SRCROOT" || return 1
  _fetch_commit aws $AWS_COMMIT "$SRCROOT" || return 1
  rm -rf "$SRCROOT/templates_parser"
  _fetch_commit templates-parser $TP_COMMIT "$SRCROOT/templates_parser"
}
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/ada-web-server < ports/ada-web-server/patches/0001-openssl4-system-libs.patch
```

**[`0001-openssl4-system-libs.patch`](patches/0001-openssl4-system-libs.patch)** — Build with OpenSSL 4, the installed zlib and OpenSSL, and GNAT 14; no libdl

> Why:
> - OpenSSL 4 has no TLSv1_method, TLSv1_1_method, TLSv1_2_method and no
>   ERR_remove_state. The versions of AWS.Net.SSL.Method stay: the generic method
>   is used and the lowest and highest protocol version are set to the wanted one.
> - The static library always carried its own copy of zlib, and the library
>   projects ssl_lib and crypto_lib wrote the directory of the libraries on the
>   build machine into the installed project. zlib, libssl and libcrypto are now
>   named by pragma Linker_Options in the units that import them.
> - SOAP.Parameters builds its list with container aggregates of a type derived from
>   a vector, which GNAT 14 does not accept: plain Append.
> - dlopen is in libc on QNX; there is no libdl.

Touches: `config/ssl/aws-net-ssl__openssl.adb`, `config/ssl/openssl/wrappers.c`, `config/ssl/ssl-thin__openssl.ads`, `include/zlib-thin.ads`, `src/soap/soap-parameters.adb`, `ssl/dl_lib.gpr` · Upstream status: OpenSSL part suitable; rest QNX packaging

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/ada-web-server; B=build/$QNX_ARCH/ada-web-server; mkdir -p $B
```

```bash
do_patch() {
  sed -i '1s,.*,#!/usr/bin/env python3,' "$SRCROOT/tools/awsascb" || return 1
  # upstream gives the shared library no version, and so no soname
  sed -i 's/^   for Library_Name use "aws";/&\n   for Library_Version use "libaws.so.'$VERSION'";/' "$SRCROOT/aws.gpr"
  grep -q 'libaws.so.'$VERSION "$SRCROOT/aws.gpr" || return 1
}
```

```bash
do_configure() {
  _aws_opts
  rm -rf "$B" && cp -a "$S" "$B" && mkdir -p "$_T/projects" "$_T/setup/src" "$_T/common/src" "$_T/host" || return 1
  # aws-os_lib constants: the template through the cross compiler, xoscons on this machine
  ( ada_host_env "$_T/host" && cd "$_T/host" \
    && gnatmake -q -gnat2022 -I"$B/config/setup" "$B/config/setup/xoscons.adb" -o xoscons -bargs -static ) || return 1
  ( ada_env && cd "$_T/setup/src" && cp "$B/config/setup/os_lib-tmplt.c" . \
    && $QNX_TRIPLE-gcc -C -E -D_QNX_SOURCE "-I$STAGE_SYSROOT$PREFIX/include" "-DTARGET=\"$QNX_TRIPLE\"" \
         -DSOCKET_openssl os_lib-tmplt.c > os_lib-tmplt.i \
    && $QNX_TRIPLE-gcc -S os_lib-tmplt.i && "$_T/host/xoscons" os_lib && rm -f os_lib-tmplt.* ) || return 1
  [ -s "$_T/setup/src/os_lib.ads" ] || { echo "!! xoscons wrote no os_lib.ads"; return 1; }
  python3 "$WS/ports/ada-web-server/files/embed-templates.py" wsdl2aws_templates "$_T/common/src" \
    "$B"/tools/wsdl2aws-templates/*.tad[sb] "$B"/tools/wsdl2aws-templates/*.macros || return 1
  cd "$_T/projects" || return 1
  printf 'abstract project AWS_LAL is\n   for Source_Dirs use ();\nend AWS_LAL;\n' > aws_lal.gpr
  printf 'with "xmlada";\nabstract project AWS_XMLADA is\n   for Source_Dirs use ();\nend AWS_XMLADA;\n' > aws_xmlada.gpr
  # zlib is the installed one, by pragma Linker_Options (see the patch): no library project for it
  printf 'abstract project Zlib is\n   for Source_Dirs use ();\n   type Yes_No is ("Yes", "No");\n   Zlib_Activated : Yes_No := "No";\nend Zlib;\n' > "$B/include/zlib/zlib.gpr"
  # SOCKET "std" here only keeps ssl_lib.gpr and crypto_lib.gpr empty (see the patch)
  cat > aws_config.gpr <<'EOG'
abstract project AWS_Config is
   for Source_Dirs use ();
   type Boolean_Type is ("true", "false");
   Zlib_Exists : Boolean_Type := "true";
   type SOCKET_Type is ("std", "openssl", "gnutls");
   SOCKET : SOCKET_Type := "std";
end AWS_Config;
EOG
  cat > aws_lib_shared.gpr <<'EOG'
abstract project AWS_Lib_Shared is
   for Source_Files use ();
   type SSL_Library_Kind is ("relocatable", "static");
   SSL_Library_Type : SSL_Library_Kind := external ("SSL_LIBRARY_TYPE", "relocatable");
   LIB_Path := ".";
   S_SSL_Lib := ""; R_SSL_Lib := ""; S_CRY_Lib := ""; R_CRY_Lib := ""; S_TLS_Lib := ""; R_TLS_Lib := "";
   LIBZ_Path := ".";
end AWS_Lib_Shared;
EOG
}
```

```bash
do_build() {
  _aws_opts; ada_env || return 1; cd "$B" || return 1
  export GPR_PROJECT_PATH="$_T/projects:$GPR_PROJECT_PATH"
  local k
  for k in $ADA_KINDS; do
    ada_lib_build $k aws.gpr "${_OPTS[@]}" -largs -lssl -lcrypto -lz -lsocket || return 1; done
  ada_lib_build static tools/tools.gpr "${_OPTS[@]}" -largs -lsocket
}
```

```bash
do_install() {
  _aws_opts; ada_env || return 1; cd "$B" || return 1
  export GPR_PROJECT_PATH="$_T/projects:$GPR_PROJECT_PATH"
  local k f D="$STAGE$PREFIX/share/doc/ada-web-server"
  for k in $ADA_KINDS; do
    ada_lib_install $k aws.gpr "${_OPTS[@]}" --build-var=AWS_BUILD || return 1; done
  ada_lib_install static tools/tools.gpr "${_OPTS[@]}" --mode=usage --no-project || return 1
  rm -rf "$STAGE$PREFIX/share/gps"
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$D" "$S/COPYING3" "$S/COPYING.RUNTIME"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- ada-web-server: AWS, the Ada Web Server: an HTTP/HTTPS/2 and WebSocket server and client library with SOAP/WSDL, sessions, the Templates_Parser engine, SMTP, POP and Jabber (package AWS.*, project "aws"), and the tools awsres, wsdl2aws, templates2ada, templatespp, webxref, aws_password, awsascb. (Not related to Amazon Web Services: those are the aws-c-* components.) TLS through OpenSSL, sockets through GNAT.Sockets (IPv4 and IPv6). Not built: ada2wsdl (needs Libadalang), LDAP. License: the library is GPL-3.0-or-later with the GCC Runtime Library Exception 3.1 (wrappers.c: GPL-2.0-or-later with the GNAT linking exception): programs that link it keep their own license. The tools are GPL-3.0-or-later without the exception.
- The upstream makefiles take the machine's own gcc for the target in several places; the recipe does what "make setup build" does for a cross target.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH ada-web-server`.

### 5. What it installs

1778 files under `/usr/local`: 2 shared-library entries, 7 programs, 1107 headers.

```
/usr/local/lib/libaws.so
/usr/local/lib/libaws.so.26.0.0
/usr/local/bin/aws_password
/usr/local/bin/awsascb
/usr/local/bin/awsres
/usr/local/bin/templates2ada
/usr/local/bin/templatespp
/usr/local/bin/webxref
/usr/local/bin/wsdl2aws
```

The complete list is `stage/<arch>/.manifest/ada-web-server` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa ada-web-server
ls dists/8.0/*/ | grep '^ada-web-server-'
```

This writes `ada-web-server-<ver>-r0.tar.gz` (run time) and `ada-web-server-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add ada-web-server
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/ada-web-server-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/ada-web-server-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_ada_web_server`](../../tests/src/) links ada-web-server the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-ada-web-server`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-ada-web-server
/usr/local/bin/qnx-port-tests/test_ada_web_server
```

```
== ada-web-server ==
  ok   ...
PASS ada-web-server
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_ada_web_server` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_ada_web_server`](../../tests/src/) -- a program linked against ada-web-server the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - …: … checks
   - awsres

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ada-web-server 26.0.0-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/ada-web-server-26.0.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ada-web-server 26.0.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/ada-web-server-26.0.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ada-web-server 26.0.0-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/ada-web-server-26.0.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ada-web-server 26.0.0-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/ada-web-server-26.0.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ada-web-server 26.0.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/ada-web-server-26.0.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ada-web-server 26.0.0-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/ada-web-server-26.0.0-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **26.0.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add ada-web-server=<version>`), sources in `ported/ada-web-server/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates ada-web-server`; port one with `scripts/port-update ada-web-server`.

<details><summary>recipe.sh</summary>

```bash
# ada-web-server: AWS, the Ada Web Server: an HTTP/HTTPS/2 and WebSocket server and client
# library with SOAP/WSDL, sessions, the Templates_Parser engine, SMTP, POP and Jabber
# (package AWS.*, project "aws"), and the tools awsres, wsdl2aws, templates2ada, templatespp,
# webxref, aws_password, awsascb. (Not related to Amazon Web Services: those are the aws-c-*
# components.)
#
# TLS through OpenSSL, sockets through GNAT.Sockets (IPv4 and IPv6). Not built: ada2wsdl
# (needs Libadalang), LDAP.
#
# License: the library is GPL-3.0-or-later with the GCC Runtime Library Exception 3.1
# (wrappers.c: GPL-2.0-or-later with the GNAT linking exception): programs that link
# it keep their own license. The tools are GPL-3.0-or-later without the exception.
VERSION=26.0.0
AWS_COMMIT=6bdc8fd1f97a701445a4b6ceb010e0de9df201ce      # tag v26.0.0
TP_COMMIT=cc94ff9833cfe776d462b490aac9727b623742c8        # its templates_parser submodule
BUILDSYS=custom
DEPS="gnat-runtime gprbuild xmlada libgpr gnatcoll-core openssl zlib"
. "$WS/ports/gprbuild/files/ada-env.sh"

_fetch_commit() { # <repository> <commit> <dir>
  git init -q "$3" && git -C "$3" fetch -q --depth 1 "https://github.com/AdaCore/$1.git" "$2" \
    && git -C "$3" checkout -q FETCH_HEAD && rm -rf "$3/.git"
}
do_fetch() {
  rm -rf "$SRCROOT" && mkdir -p "$SRCROOT" || return 1
  _fetch_commit aws $AWS_COMMIT "$SRCROOT" || return 1
  rm -rf "$SRCROOT/templates_parser"
  _fetch_commit templates-parser $TP_COMMIT "$SRCROOT/templates_parser"
}

# The upstream makefiles take the machine's own gcc for the target in several places; the
# recipe does what "make setup build" does for a cross target.
_aws_opts() {
_T="$B/$QNX_TRIPLE"
_OPTS=( -XTGT_DIR="$_T" -XTARGET="$QNX_TRIPLE" -XPRJ_TARGET=UNIX -XPRJ_BUILD=Release
        -XPRJ_SOCKLIB=gnat -XSOCKET=openssl -XSSL_DYNAMIC=false -XPRJ_XMLADA=Installed
        -XPRJ_LAL=Disabled -XPRJ_LDAP=Disabled )
}
do_patch() {
  sed -i '1s,.*,#!/usr/bin/env python3,' "$SRCROOT/tools/awsascb" || return 1
  # upstream gives the shared library no version, and so no soname
  sed -i 's/^   for Library_Name use "aws";/&\n   for Library_Version use "libaws.so.'$VERSION'";/' "$SRCROOT/aws.gpr"
  grep -q 'libaws.so.'$VERSION "$SRCROOT/aws.gpr" || return 1
}
do_configure() {
  _aws_opts
  rm -rf "$B" && cp -a "$S" "$B" && mkdir -p "$_T/projects" "$_T/setup/src" "$_T/common/src" "$_T/host" || return 1
  # aws-os_lib constants: the template through the cross compiler, xoscons on this machine
  ( ada_host_env "$_T/host" && cd "$_T/host" \
    && gnatmake -q -gnat2022 -I"$B/config/setup" "$B/config/setup/xoscons.adb" -o xoscons -bargs -static ) || return 1
  ( ada_env && cd "$_T/setup/src" && cp "$B/config/setup/os_lib-tmplt.c" . \
    && $QNX_TRIPLE-gcc -C -E -D_QNX_SOURCE "-I$STAGE_SYSROOT$PREFIX/include" "-DTARGET=\"$QNX_TRIPLE\"" \
         -DSOCKET_openssl os_lib-tmplt.c > os_lib-tmplt.i \
    && $QNX_TRIPLE-gcc -S os_lib-tmplt.i && "$_T/host/xoscons" os_lib && rm -f os_lib-tmplt.* ) || return 1
  [ -s "$_T/setup/src/os_lib.ads" ] || { echo "!! xoscons wrote no os_lib.ads"; return 1; }
  python3 "$WS/ports/ada-web-server/files/embed-templates.py" wsdl2aws_templates "$_T/common/src" \
    "$B"/tools/wsdl2aws-templates/*.tad[sb] "$B"/tools/wsdl2aws-templates/*.macros || return 1
  cd "$_T/projects" || return 1
  printf 'abstract project AWS_LAL is\n   for Source_Dirs use ();\nend AWS_LAL;\n' > aws_lal.gpr
  printf 'with "xmlada";\nabstract project AWS_XMLADA is\n   for Source_Dirs use ();\nend AWS_XMLADA;\n' > aws_xmlada.gpr
  # zlib is the installed one, by pragma Linker_Options (see the patch): no library project for it
  printf 'abstract project Zlib is\n   for Source_Dirs use ();\n   type Yes_No is ("Yes", "No");\n   Zlib_Activated : Yes_No := "No";\nend Zlib;\n' > "$B/include/zlib/zlib.gpr"
  # SOCKET "std" here only keeps ssl_lib.gpr and crypto_lib.gpr empty (see the patch)
  cat > aws_config.gpr <<'EOG'
abstract project AWS_Config is
   for Source_Dirs use ();
   type Boolean_Type is ("true", "false");
   Zlib_Exists : Boolean_Type := "true";
   type SOCKET_Type is ("std", "openssl", "gnutls");
   SOCKET : SOCKET_Type := "std";
end AWS_Config;
EOG
  cat > aws_lib_shared.gpr <<'EOG'
abstract project AWS_Lib_Shared is
   for Source_Files use ();
   type SSL_Library_Kind is ("relocatable", "static");
   SSL_Library_Type : SSL_Library_Kind := external ("SSL_LIBRARY_TYPE", "relocatable");
   LIB_Path := ".";
   S_SSL_Lib := ""; R_SSL_Lib := ""; S_CRY_Lib := ""; R_CRY_Lib := ""; S_TLS_Lib := ""; R_TLS_Lib := "";
   LIBZ_Path := ".";
end AWS_Lib_Shared;
EOG
}
do_build() {
  _aws_opts; ada_env || return 1; cd "$B" || return 1
  export GPR_PROJECT_PATH="$_T/projects:$GPR_PROJECT_PATH"
  local k
  for k in $ADA_KINDS; do
    ada_lib_build $k aws.gpr "${_OPTS[@]}" -largs -lssl -lcrypto -lz -lsocket || return 1; done
  ada_lib_build static tools/tools.gpr "${_OPTS[@]}" -largs -lsocket
}
do_install() {
  _aws_opts; ada_env || return 1; cd "$B" || return 1
  export GPR_PROJECT_PATH="$_T/projects:$GPR_PROJECT_PATH"
  local k f D="$STAGE$PREFIX/share/doc/ada-web-server"
  for k in $ADA_KINDS; do
    ada_lib_install $k aws.gpr "${_OPTS[@]}" --build-var=AWS_BUILD || return 1; done
  ada_lib_install static tools/tools.gpr "${_OPTS[@]}" --mode=usage --no-project || return 1
  rm -rf "$STAGE$PREFIX/share/gps"
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$D" "$S/COPYING3" "$S/COPYING.RUNTIME"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
