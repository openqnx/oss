# gnatcoll-db 26.0.0

> GNAT Components Collection: SQL database packages and tools

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/AdaCore/gnatcoll-db.git (tag `v26.0.0`) |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`gnat-runtime`](../gnat-runtime/) [`gprbuild`](../gprbuild/) [`xmlada`](../xmlada/) [`libgpr`](../libgpr/) [`gnatcoll-core`](../gnatcoll-core/) [`gnatcoll-bindings`](../gnatcoll-bindings/) [`sqlite`](../sqlite/) [`postgresql`](../postgresql/) |
| Run-time dependencies | [`gnat-runtime`](../gnat-runtime/) [`gnatcoll-bindings`](../gnatcoll-bindings/) [`gnatcoll-core`](../gnatcoll-core/) [`libgpr`](../libgpr/) [`libiconv`](../libiconv/) [`postgresql`](../postgresql/) [`sqlite`](../sqlite/) [`xmlada`](../xmlada/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_gnatcoll_db`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `gnatcoll-db` (programs, shared libraries, run-time data) and `gnatcoll-db-dev` (headers, pkg-config/CMake files, static libraries; needs `gnatcoll-db`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`gnatcoll-db`](https://openqnx.github.io/oss/package/x86_64/gnatcoll-db.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gnatcoll-db.html)) · [`gnatcoll-db-dev`](https://openqnx.github.io/oss/package/x86_64/gnatcoll-db-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/gnatcoll-db-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add gnatcoll-db` (dependencies come along); one version: `apk add gnatcoll-db=<version>` | `apk del gnatcoll-db` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install gnatcoll-db` (dependencies first) | `oss-get remove gnatcoll-db` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`gnatcoll-db-dev` the same way, by its own name (`apk add gnatcoll-db-dev`, `oss-get install gnatcoll-db-dev`, by hand with its own file and list `gnatcoll-db-dev.list`); remove it before `gnatcoll-db`, which it needs.

```sh
# on the QNX target, as root
apk add gnatcoll-db gnatcoll-db-dev
apk add qnx-test-gnatcoll-db && /usr/local/bin/qnx-port-tests/test_gnatcoll_db    # its on-target test, from tests-8.0.6-<arch>-g
apk del gnatcoll-db gnatcoll-db-dev qnx-test-gnatcoll-db
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/gnatcoll-db.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/gnatcoll-db.list
rm var/lib/manual/gnatcoll-db.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild gnatcoll-db` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild gnat-runtime gprbuild xmlada libgpr gnatcoll-core gnatcoll-bindings sqlite postgresql
```

<details><summary>Full build chain (28)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`gmp`](../gmp/) [`gnat-runtime`](../gnat-runtime/) [`gnatcoll-bindings`](../gnatcoll-bindings/) [`gnatcoll-core`](../gnatcoll-core/) [`gprbuild`](../gprbuild/) [`icu`](../icu/) [`libffi`](../libffi/) [`libgpr`](../libgpr/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`libuuid`](../libuuid/) [`libxml2`](../libxml2/) [`libxslt`](../libxslt/) [`lz4`](../lz4/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`postgresql`](../postgresql/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xmlada`](../xmlada/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v26.0.0 --recurse-submodules --shallow-submodules \
    https://github.com/AdaCore/gnatcoll-db.git src/gnatcoll-db
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/gnatcoll-db; B=build/$QNX_ARCH/gnatcoll-db; mkdir -p $B
```

```bash
do_patch() {
  # QNX has no "python", the python3 component installs python3
  sed -i 's/(Command     => "python",/(Command     => "python3",/' "$SRCROOT/gnatcoll_db2ada/gnatcoll-db2ada-main.adb"
  grep -q '"python3",' "$SRCROOT/gnatcoll_db2ada/gnatcoll-db2ada-main.adb"
}
```

```bash
do_configure() { rm -rf "$B" && cp -a "$S" "$B"; }
```

```bash
do_build() {
  ada_env || return 1; cd "$B" || return 1; _paths
  local k p
  for k in $ADA_KINDS; do for p in $_LIBS; do
    ada_lib_build $k $p/gnatcoll_$p.gpr "${_OPTS[@]}" || return 1; done; done
  for p in $_TOOLS; do ada_lib_build static $p.gpr "${_OPTS[@]}" || return 1; done
}
```

```bash
do_install() {
  ada_env || return 1; cd "$B" || return 1; _paths
  local k p
  for k in $ADA_KINDS; do for p in $_LIBS; do
    ada_lib_install $k $p/gnatcoll_$p.gpr "${_OPTS[@]}" --install-name=gnatcoll_$p || return 1; done; done
  for p in $_TOOLS; do
    ada_lib_install static $p.gpr "${_OPTS[@]}" --mode=usage --no-project || return 1; done
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$STAGE$PREFIX/share/doc/gnatcoll-db" "$S/COPYING3" "$S/COPYING.RUNTIME"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- gnatcoll-db: GNATcoll database packages: GNATCOLL.SQL with its ORM (gnatcoll_sql), the SQLite and PostgreSQL back ends (gnatcoll_sqlite, gnatcoll_postgres), the cross-reference database GNATCOLL.Xref (gnatcoll_xref), and the tools gnatcoll_db2ada, gnatcoll_sqlite2ada, gnatcoll_postgres2ada, gnatcoll_all2ada (database schema -> Ada; their -orm output uses share/gnatcoll/dborm.py and python3) and gnatinspect. License: gnatcoll_sql, gnatcoll_sqlite and gnatcoll_postgres are GPL-3.0-or-later with the GCC Runtime Library Exception 3.1 (the GNADE part of gnatcoll_postgres: GPL-2.0-or-later with the equivalent GNAT exception). GNATCOLL.Xref (gnatcoll_xref) is GPL-3.0-or-later WITHOUT the exception: a program that links it is under the GPL.
- dborm.py (gnatcoll_db2ada -orm)
- GNATCOLL_SQLITE=external: the sqlite component, not the copy in the release

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH gnatcoll-db`.

### 5. What it installs

203 files under `/usr/local`: 8 shared-library entries, 5 programs, 111 headers.

```
/usr/local/lib/libgnatcoll_postgres.so
/usr/local/lib/libgnatcoll_postgres.so.26.0.0
/usr/local/lib/libgnatcoll_sql.so
/usr/local/lib/libgnatcoll_sql.so.26.0.0
/usr/local/lib/libgnatcoll_sqlite.so
/usr/local/lib/libgnatcoll_sqlite.so.26.0.0
/usr/local/lib/libgnatcoll_xref.so
/usr/local/lib/libgnatcoll_xref.so.26.0.0
/usr/local/bin/gnatcoll_all2ada
/usr/local/bin/gnatcoll_db2ada
/usr/local/bin/gnatcoll_postgres2ada
/usr/local/bin/gnatcoll_sqlite2ada
/usr/local/bin/gnatinspect
```

The complete list is `stage/<arch>/.manifest/gnatcoll-db` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa gnatcoll-db
ls dists/8.0/*/ | grep '^gnatcoll-db-'
```

This writes `gnatcoll-db-<ver>-r0.tar.gz` (run time) and `gnatcoll-db-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add gnatcoll-db
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/gnatcoll-db-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/gnatcoll-db-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_gnatcoll_db`](../../tests/src/) links gnatcoll-db the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-gnatcoll-db`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-gnatcoll-db
/usr/local/bin/qnx-port-tests/test_gnatcoll_db
```

```
== gnatcoll-db ==
  ok   ...
PASS gnatcoll-db
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_gnatcoll_db` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_gnatcoll_db`](../../tests/src/) -- a program linked against gnatcoll-db the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - …: … checks
   - gnatcoll_sqlite2ada writes demo.ads

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnatcoll-db 26.0.0-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/gnatcoll-db-26.0.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnatcoll-db 26.0.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/gnatcoll-db-26.0.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnatcoll-db 26.0.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/gnatcoll-db-26.0.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnatcoll-db 26.0.0-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/gnatcoll-db-26.0.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnatcoll-db 26.0.0-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/gnatcoll-db-26.0.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | gnatcoll-db 26.0.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/gnatcoll-db-26.0.0-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **26.0.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add gnatcoll-db=<version>`), sources in `ported/gnatcoll-db/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates gnatcoll-db`; port one with `scripts/port-update gnatcoll-db`.

<details><summary>recipe.sh</summary>

```bash
# gnatcoll-db: GNATcoll database packages: GNATCOLL.SQL with its ORM (gnatcoll_sql), the
# SQLite and PostgreSQL back ends (gnatcoll_sqlite, gnatcoll_postgres), the cross-reference
# database GNATCOLL.Xref (gnatcoll_xref), and the tools gnatcoll_db2ada, gnatcoll_sqlite2ada,
# gnatcoll_postgres2ada, gnatcoll_all2ada (database schema -> Ada; their -orm output uses
# share/gnatcoll/dborm.py and python3) and gnatinspect.
#
# License: gnatcoll_sql, gnatcoll_sqlite and gnatcoll_postgres are GPL-3.0-or-later with the
# GCC Runtime Library Exception 3.1 (the GNADE part of gnatcoll_postgres: GPL-2.0-or-later
# with the equivalent GNAT exception). GNATCOLL.Xref (gnatcoll_xref) is GPL-3.0-or-later
# WITHOUT the exception: a program that links it is under the GPL.
VERSION=26.0.0; GIT=https://github.com/AdaCore/gnatcoll-db.git; REF=v26.0.0
BUILDSYS=custom
DEPS="gnat-runtime gprbuild xmlada libgpr gnatcoll-core gnatcoll-bindings sqlite postgresql"
# dborm.py (gnatcoll_db2ada -orm)
RUNTIME_DEPS="python3"
. "$WS/ports/gprbuild/files/ada-env.sh"
_LIBS="sql sqlite postgres xref"
_TOOLS="gnatcoll_db2ada/gnatcoll_db2ada gnatcoll_db2ada/gnatcoll_sqlite2ada
        gnatcoll_db2ada/gnatcoll_postgres2ada gnatcoll_db2ada/gnatcoll_all2ada gnatinspect/gnatinspect"
# GNATCOLL_SQLITE=external: the sqlite component, not the copy in the release
_OPTS=( -XGNATCOLL_VERSION=$VERSION -XGNATCOLL_SQLITE=external )
do_patch() {
  # QNX has no "python", the python3 component installs python3
  sed -i 's/(Command     => "python",/(Command     => "python3",/' "$SRCROOT/gnatcoll_db2ada/gnatcoll-db2ada-main.adb"
  grep -q '"python3",' "$SRCROOT/gnatcoll_db2ada/gnatcoll-db2ada-main.adb"
}
do_configure() { rm -rf "$B" && cp -a "$S" "$B"; }
_paths() { export GPR_PROJECT_PATH="$B/sql:$B/sqlite:$B/postgres:$B/xref:$GPR_PROJECT_PATH"; }
do_build() {
  ada_env || return 1; cd "$B" || return 1; _paths
  local k p
  for k in $ADA_KINDS; do for p in $_LIBS; do
    ada_lib_build $k $p/gnatcoll_$p.gpr "${_OPTS[@]}" || return 1; done; done
  for p in $_TOOLS; do ada_lib_build static $p.gpr "${_OPTS[@]}" || return 1; done
}
do_install() {
  ada_env || return 1; cd "$B" || return 1; _paths
  local k p
  for k in $ADA_KINDS; do for p in $_LIBS; do
    ada_lib_install $k $p/gnatcoll_$p.gpr "${_OPTS[@]}" --install-name=gnatcoll_$p || return 1; done; done
  for p in $_TOOLS; do
    ada_lib_install static $p.gpr "${_OPTS[@]}" --mode=usage --no-project || return 1; done
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$STAGE$PREFIX/share/doc/gnatcoll-db" "$S/COPYING3" "$S/COPYING.RUNTIME"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
