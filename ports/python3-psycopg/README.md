# python3-psycopg 3.3.11

> PostgreSQL adapter for Python (psycopg 3: pure-Python implementation over libpq)

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/dd/4d/f5955b4ab84f3625b65c54748def895646da82b5c98a89c59680401245c0/psycopg-3.3.11.tar.gz |
| SHA-256 | `4def5804265c295cf4ceb25687864f9e1dcb10960d2aa3696f00976e8c4583c4` |
| Build system | custom (see recipe) |
| QNX patches | 2 |
| Build dependencies | [`python3`](../python3/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_psycopg`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-psycopg`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-psycopg`](https://openqnx.github.io/oss/package/x86_64/python3-psycopg.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-psycopg.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-psycopg` (dependencies come along); one version: `apk add python3-psycopg=<version>` | `apk del python3-psycopg` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-psycopg` (dependencies first) | `oss-get remove python3-psycopg` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-psycopg && /usr/local/bin/qnx-port-tests/test_python3_psycopg    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-psycopg qnx-test-python3-psycopg
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-psycopg.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-psycopg.list
rm var/lib/manual/python3-psycopg.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-psycopg` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (15 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3
```

<details><summary>Full build chain (15)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/dd/4d/f5955b4ab84f3625b65c54748def895646da82b5c98a89c59680401245c0/psycopg-3.3.11.tar.gz
mkdir -p dist src/python3-psycopg
curl -fL -o dist/$(basename $URL) $URL
echo "4def5804265c295cf4ceb25687864f9e1dcb10960d2aa3696f00976e8c4583c4  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-psycopg --strip-components=1
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-psycopg < ports/python3-psycopg/patches/0001-qnx-libpq-soname.patch
patch -p1 -d src/python3-psycopg < ports/python3-psycopg/patches/0002-qnx-epoll-without-oneshot.patch
```

**[`0001-qnx-libpq-soname.patch`](patches/0001-qnx-libpq-soname.patch)** — Open libpq by its soname on QNX, where find_library() finds nothing

> ctypes.util.find_library() asks ldconfig, gcc or ld, none of which a QNX
> target has, so it answers None and importing psycopg stopped with
> "libpq library not found" (no implementation available). The runtime
> loader finds libpq.so.5, the soname of the postgresql component's libpq,
> on its own search path.

Touches: `psycopg/pq/misc.py` · Upstream status: QNX-specific

**[`0002-qnx-epoll-without-oneshot.patch`](patches/0002-qnx-epoll-without-oneshot.patch)** — Build the epoll event masks only where select has EPOLLONESHOT

> QNX's Python has select.epoll (QNX's epoll emulation) but no
> select.EPOLLONESHOT, so importing psycopg stopped with "module 'select'
> has no attribute 'EPOLLONESHOT'" while building the masks of
> wait_epoll(). That function is used only when asked for
> (PSYCOPG_WAIT_FUNC=wait_epoll); the default wait is wait_poll() here.
> Without the flag the masks are left empty, as on systems without epoll.

Touches: `psycopg/waiting.py` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-psycopg; B=build/$QNX_ARCH/python3-psycopg; mkdir -p $B
```

```bash
do_build() { qnx_py_wheel_pure; }
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- psycopg 3: the PostgreSQL adapter for Python (connections, cursors, COPY, pipelines, asyncio, server-side cursors, type adaptation). The pure-Python implementation ("python"): it calls libpq through ctypes, so it needs the postgresql component's libpq.so.5 at run time and nothing compiled for Python. Built from the source distribution (patch 0001: libpq is opened by its soname on QNX, where ctypes.util.find_library() finds nothing). The optional C implementation (the separate psycopg-c distribution, a Cython extension that also needs pg_config at build time) is not built: the Python one is complete and needs no compiler.
- Python modules are imported, not linked; libpq is loaded through ctypes.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-psycopg`.

### 5. What it installs

90 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-psycopg` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-psycopg
ls dists/8.0/*/ | grep '^python3-psycopg-'
```

This writes `python3-psycopg-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-psycopg
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-psycopg-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-psycopg-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_psycopg`](../../tests/src/) links python3-psycopg the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-psycopg`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-psycopg
/usr/local/bin/qnx-port-tests/test_python3_psycopg
```

```
== python3-psycopg ==
  ok   ...
PASS python3-psycopg
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_psycopg` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_psycopg`](../../tests/src/) -- a program linked against python3-psycopg the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - server started
   - the … implementation
   - psycopg_c …, the same version as psycopg
   - libpq 19 or later
   - connect: server 19, UTF-8
   - hi!
   - round trip: Decimal, float, bool, UTF-8 text, bytea, date, interval, UUID, int[] and text[] with NULL
   - jsonb
   - timestamptz: the same instant
   - timestamptz in the session time zone Asia/Seoul (+09:00)
   - an aware datetime parameter
   - executemany: rowcount 3
   - fetchall and description
   - an exception in transaction() rolls it back
   - transaction() commits
   - a UNIQUE violation raises UniqueViolation
   - a UNIQUE violation raises UniqueViolation, SQLSTATE 23505
   - sql.SQL / sql.Identifier composition
   - autocommit: visible to another connection
   - COPY FROM STDIN: 1000 rows with write_row
   - row 0 한
   - COPY TO STDOUT: raw blocks
   - a server-side (named) cursor iterated in batches of 100
   - prepare=True: a prepared statement on the server
   - pipeline mode: five queries
   - ... and 3 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-psycopg 3.3.10-r0 | ✅ PASS | 2026-12-13 | [log](../../tests/logs/8.0.6/aarch64le/python3-psycopg-3.3.10-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-psycopg 3.3.11-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-psycopg-3.3.11-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-psycopg 3.3.11-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/python3-psycopg-3.3.11-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-psycopg 3.3.10-r0 | ✅ PASS | 2026-12-13 | [log](../../tests/logs/8.0.6/x86_64/python3-psycopg-3.3.10-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-psycopg 3.3.11-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/python3-psycopg-3.3.11-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-psycopg 3.3.11-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/python3-psycopg-3.3.11-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.3.11**. Kept from earlier: `3.3.10` ([recipe and patches](versions/3.3.10/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-psycopg=<version>`), sources in `ported/python3-psycopg/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-psycopg`; port one with `scripts/port-update python3-psycopg`.

<details><summary>recipe.sh</summary>

```bash
# psycopg 3: the PostgreSQL adapter for Python (connections, cursors, COPY,
# pipelines, asyncio, server-side cursors, type adaptation).
# The pure-Python implementation ("python"): it calls libpq through ctypes,
# so it needs the postgresql component's libpq.so.5 at run time and nothing
# compiled for Python. Built from the source distribution (patch 0001:
# libpq is opened by its soname on QNX, where ctypes.util.find_library()
# finds nothing). The optional C implementation (the separate psycopg-c
# distribution, a Cython extension that also needs pg_config at build time)
# is not built: the Python one is complete and needs no compiler.
VERSION=3.3.11
TARBALL=https://files.pythonhosted.org/packages/dd/4d/f5955b4ab84f3625b65c54748def895646da82b5c98a89c59680401245c0/psycopg-3.3.11.tar.gz
SHA256=4def5804265c295cf4ceb25687864f9e1dcb10960d2aa3696f00976e8c4583c4
DEPS="python3"
# Python modules are imported, not linked; libpq is loaded through ctypes.
RUNTIME_DEPS="python3 postgresql"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
