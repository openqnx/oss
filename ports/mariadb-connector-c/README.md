# mariadb-connector-c 3.4.12

> mariadb-connector-c: MariaDB and MySQL client library (libmariadb, the mysql_* C API) and its plugins

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/mariadb-corporation/mariadb-connector-c.git (tag `v3.4.12`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`openssl`](../openssl/) [`zlib`](../zlib/) [`zstd`](../zstd/) [`curl`](../curl/) [`krb5`](../krb5/) |
| Run-time dependencies | [`curl`](../curl/) [`krb5`](../krb5/) [`openssl`](../openssl/) [`zlib`](../zlib/) [`zstd`](../zstd/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_mariadb_connector_c`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `mariadb-connector-c` (programs, shared libraries, run-time data) and `mariadb-connector-c-dev` (headers, pkg-config/CMake files, static libraries; needs `mariadb-connector-c`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`mariadb-connector-c`](https://openqnx.github.io/oss/package/x86_64/mariadb-connector-c.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mariadb-connector-c.html)) · [`mariadb-connector-c-dev`](https://openqnx.github.io/oss/package/x86_64/mariadb-connector-c-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mariadb-connector-c-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add mariadb-connector-c` (dependencies come along); one version: `apk add mariadb-connector-c=<version>` | `apk del mariadb-connector-c` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install mariadb-connector-c` (dependencies first) | `oss-get remove mariadb-connector-c` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`mariadb-connector-c-dev` the same way, by its own name (`apk add mariadb-connector-c-dev`, `oss-get install mariadb-connector-c-dev`, by hand with its own file and list `mariadb-connector-c-dev.list`); remove it before `mariadb-connector-c`, which it needs.

```sh
# on the QNX target, as root
apk add mariadb-connector-c mariadb-connector-c-dev
apk add qnx-test-mariadb-connector-c && /usr/local/bin/qnx-port-tests/test_mariadb_connector_c    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del mariadb-connector-c mariadb-connector-c-dev qnx-test-mariadb-connector-c
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/mariadb-connector-c.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/mariadb-connector-c.list
rm var/lib/manual/mariadb-connector-c.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild mariadb-connector-c` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (28 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild openssl zlib zstd curl krb5
```

<details><summary>Full build chain (28)</summary>

[`brotli`](../brotli/) [`bzip2`](../bzip2/) [`c-ares`](../c-ares/) [`curl`](../curl/) [`e2fsprogs`](../e2fsprogs/) [`expat`](../expat/) [`file`](../file/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`krb5`](../krb5/) [`libarchive`](../libarchive/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`libuuid`](../libuuid/) [`libxml2`](../libxml2/) [`lz4`](../lz4/) [`ncurses`](../ncurses/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v3.4.12 --recurse-submodules --shallow-submodules \
    https://github.com/mariadb-corporation/mariadb-connector-c.git src/mariadb-connector-c
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/mariadb-connector-c -B build/$QNX_ARCH/mariadb-connector-c -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DWITH_SSL=OPENSSL \
      -DWITH_EXTERNAL_ZLIB=ON \
      -DWITH_CURL=ON \
      -DWITH_UNIT_TESTS=OFF \
      -DWITH_DOCS=OFF \
      -DGSSAPI_FLAVOR=MIT \
      -DGSSAPI_INCS= \
      "-DGSSAPI_LIBS=gssapi_krb5;krb5;k5crypto;com_err" \
      -DINSTALL_LIBDIR=lib \
      -DINSTALL_PCDIR=lib/pkgconfig \
      -DINSTALL_PLUGINDIR=lib/mariadb/plugin \
      -DINSTALL_INCLUDEDIR=include/mariadb \
      -DINSTALL_MANDIR=share/man \
      -DLIBRESSL_RESULT=1 \
      -DLIBRESSL_RESULT__TRYRUN_OUTPUT= \
      -DMARIADB_UNIX_ADDR=/tmp/mysql.sock
cmake --build build/$QNX_ARCH/mariadb-connector-c -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/mariadb-connector-c
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- mariadb-connector-c: the client library for MariaDB and MySQL servers (libmariadb, the mysql_* C API: connections over TCP, UNIX sockets and TLS, prepared statements, the non-blocking API, dynamic columns, the binary-log replication API), its authentication, compression and I/O plugins, and mariadb_config. LGPL-2.1-or-later, with the scramble code of ma_password.c under the PHP License 3.0 and the GSSAPI plugin under BSD-2-Clause.
- openssl: TLS and the sha256/caching_sha2/ed25519/parsec password plugins. zlib and zstd: protocol compression. curl: the remote_io plugin (LOAD DATA LOCAL INFILE from a URL).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH mariadb-connector-c`.

### 5. What it installs

150 files under `/usr/local`: 2 shared-library entries, 1 programs, 15 headers.

```
/usr/local/lib/libmariadb.so
/usr/local/lib/libmariadb.so.3
/usr/local/bin/mariadb_config
```

The complete list is `stage/<arch>/.manifest/mariadb-connector-c` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa mariadb-connector-c
ls dists/8.0/*/ | grep '^mariadb-connector-c-'
```

This writes `mariadb-connector-c-<ver>-r0.tar.gz` (run time) and `mariadb-connector-c-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add mariadb-connector-c
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/mariadb-connector-c-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/mariadb-connector-c-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_mariadb_connector_c`](../../tests/src/) links mariadb-connector-c the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-mariadb-connector-c`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-mariadb-connector-c
/usr/local/bin/qnx-port-tests/test_mariadb_connector_c
```

```
== mariadb-connector-c ==
  ok   ...
PASS mariadb-connector-c
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_mariadb_connector_c` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_mariadb_connector_c`](../../tests/src/) -- a program linked against mariadb-connector-c the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - the library's version is the headers' version
   - client version 3.4 or newer
   - mysql_library_init
   - the library is thread safe
   - mysql_init
   - a new handle has no error
   - MYSQL_OPT_CONNECT_TIMEOUT set and read back
   - MYSQL_OPT_RECONNECT set and read back
   - MYSQL_SET_CHARSET_NAME accepted
   - an unknown option is refused
   - mysql_hex_string: 414201FF
   - mysql_escape_string escapes quote, double quote, backslash and newline
   - utf8mb4 by name: up to 4 bytes per character
   - character set 8 is latin1
   - an unknown character set is not found
   - dynamic column blob created (columns 1 and 5)
   - the blob is valid and has 2 columns
   - column 1 is the integer -42
   - column 5 is the string qnx
   - column 5 exists, column 2 does not
   - as JSON: {\"1\":-42,\"5\":\"qnx\"}
   - the test server starts on 127.0.0.1
   - a port nothing listens on: client error 2002 or 2003, SQLSTATE HY000
   - a rejected login: server error 1045, SQLSTATE 28000, the server's text
   - login accepted over TCP
   - ... and 18 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mariadb-connector-c 3.4.11-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/mariadb-connector-c-3.4.11-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mariadb-connector-c 3.4.11-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/mariadb-connector-c-3.4.11-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mariadb-connector-c 3.4.12-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/mariadb-connector-c-3.4.12-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mariadb-connector-c 3.4.11-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/mariadb-connector-c-3.4.11-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mariadb-connector-c 3.4.11-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/mariadb-connector-c-3.4.11-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mariadb-connector-c 3.4.12-r0 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/mariadb-connector-c-3.4.12-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.4.12**. Kept from earlier: `3.4.11` ([recipe and patches](versions/3.4.11/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add mariadb-connector-c=<version>`), sources in `ported/mariadb-connector-c/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates mariadb-connector-c`; port one with `scripts/port-update mariadb-connector-c`.

<details><summary>recipe.sh</summary>

```bash
# mariadb-connector-c: the client library for MariaDB and MySQL servers
# (libmariadb, the mysql_* C API: connections over TCP, UNIX sockets and TLS,
# prepared statements, the non-blocking API, dynamic columns, the binary-log
# replication API), its authentication, compression and I/O plugins, and
# mariadb_config. LGPL-2.1-or-later, with the scramble code of ma_password.c
# under the PHP License 3.0 and the GSSAPI plugin under BSD-2-Clause.
VERSION=3.4.12; GIT=https://github.com/mariadb-corporation/mariadb-connector-c.git; REF=v3.4.12
# openssl: TLS and the sha256/caching_sha2/ed25519/parsec password plugins.
# zlib and zstd: protocol compression. curl: the remote_io plugin (LOAD DATA
# LOCAL INFILE from a URL).
DEPS="openssl zlib zstd curl krb5"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=(
  -DWITH_SSL=OPENSSL -DWITH_EXTERNAL_ZLIB=ON -DWITH_CURL=ON
  # The unit tests need a running server; the manual pages come from a
  # separate documentation checkout that is not fetched.
  -DWITH_UNIT_TESTS=OFF -DWITH_DOCS=OFF
  # The GSSAPI (Kerberos) authentication plugin: name the MIT Kerberos
  # libraries here, because the detection otherwise runs krb5-config, which
  # answers with the include and library directories of the target's
  # installation prefix and not of the staging tree.
  -DGSSAPI_FLAVOR=MIT -DGSSAPI_INCS= "-DGSSAPI_LIBS=gssapi_krb5;krb5;k5crypto;com_err"
  # The default layout puts the library in lib/mariadb, which is not on the
  # loader's search path: the library goes to lib, the plugins stay in
  # lib/mariadb/plugin (the directory compiled into the library).
  -DINSTALL_LIBDIR=lib -DINSTALL_PCDIR=lib/pkgconfig -DINSTALL_PLUGINDIR=lib/mariadb/plugin
  -DINSTALL_INCLUDEDIR=include/mariadb -DINSTALL_MANDIR=share/man
  # The "is this LibreSSL?" check runs a program, which a cross build cannot:
  # the answer is that the program does not print a LibreSSL version.
  -DLIBRESSL_RESULT=1 -DLIBRESSL_RESULT__TRYRUN_OUTPUT=
  # The default socket path of a server on the same machine.
  -DMARIADB_UNIX_ADDR=/tmp/mysql.sock
)
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
