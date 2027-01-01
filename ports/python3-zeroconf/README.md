# python3-zeroconf 0.154.1

> Multicast DNS service discovery (mDNS/DNS-SD) for Python

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/66/84/bfbf32f777495ff9d96aff380570cd1b38e05f8787c0d6d4cc6a144c2033/zeroconf-0.154.1.tar.gz |
| SHA-256 | `2fca3578ef75cbb4d623b35679849b7dfbb2ed956910153039354d297e1910b9` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-ifaddr`](../python3-ifaddr/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_zeroconf`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-zeroconf`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-zeroconf`](https://openqnx.github.io/oss/package/x86_64/python3-zeroconf.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-zeroconf.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-zeroconf` (dependencies come along); one version: `apk add python3-zeroconf=<version>` | `apk del python3-zeroconf` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-zeroconf` (dependencies first) | `oss-get remove python3-zeroconf` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-zeroconf && /usr/local/bin/qnx-port-tests/test_python3_zeroconf    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-zeroconf qnx-test-python3-zeroconf
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-zeroconf.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-zeroconf.list
rm var/lib/manual/python3-zeroconf.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-zeroconf` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (16 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 python3-ifaddr
```

<details><summary>Full build chain (16)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-ifaddr`](../python3-ifaddr/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/66/84/bfbf32f777495ff9d96aff380570cd1b38e05f8787c0d6d4cc6a144c2033/zeroconf-0.154.1.tar.gz
mkdir -p dist src/python3-zeroconf
curl -fL -o dist/$(basename $URL) $URL
echo "2fca3578ef75cbb4d623b35679849b7dfbb2ed956910153039354d297e1910b9  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-zeroconf --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-zeroconf; B=build/$QNX_ARCH/python3-zeroconf; mkdir -p $B
```

```bash
do_configure() { qnx_py_venv "setuptools>=77.0" "Cython>=3.0.8" "poetry-core>=2.1.0"; }
```

```bash
do_build() {
  rm -rf "$S/build"
  REQUIRE_CYTHON=1 CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV" qnx_py_wheel || return 1
  local n; n=$("$WS/hosttools/bin/python$QNX_PYV" -m zipfile -l "$B"/wheel/*.whl | grep -c '\.so')
  [ "$n" -eq 18 ] || { echo "zeroconf: $n of 18 extension modules in the wheel"; return 1; }
}
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- zeroconf: multicast DNS service discovery (mDNS/DNS-SD, RFC 6762/6763) in Python -- register services, browse for them, resolve names; synchronous (Zeroconf, ServiceBrowser) and asyncio (AsyncZeroconf) interfaces. The daemon counterpart is ports/avahi; this one needs no daemon. Built with its optional Cython extensions (the packet parser, cache and handlers: 18 modules), generated on the build machine and cross compiled like msgpack's (scripts/lib/pywheel.sh); the same modules stay in the package as Python sources. The build script falls back to a pure-Python package without a word when an extension does not compile: REQUIRE_CYTHON makes a missing Cython an error, and the build checks that the wheel holds the 18 modules.
- Python modules are imported, not linked: what they need is named here.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-zeroconf`.

### 5. What it installs

74 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-zeroconf` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-zeroconf
ls dists/8.0/*/ | grep '^python3-zeroconf-'
```

This writes `python3-zeroconf-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-zeroconf
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-zeroconf-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-zeroconf-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_zeroconf`](../../tests/src/) links python3-zeroconf the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-zeroconf`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-zeroconf
/usr/local/bin/qnx-port-tests/test_python3_zeroconf
```

```
== python3-zeroconf ==
  ok   ...
PASS python3-zeroconf
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_zeroconf` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_zeroconf`](../../tests/src/) -- a program linked against python3-zeroconf the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - zeroconf 0.154.1
   - the Cython-compiled modules are loaded, not the Python fallback
   - a response with four answers: header flags 0x8400, answer count 4 (… bytes)
   - names are compressed: each label sequence is written once
   - DNSPointer
   - SRV: port 8123, target host1.local., cache-flush bit; PTR: type to instance, TTL 4500
   - TXT bytes and the A record 192.0.2.7
   - a PTR query is built and parsed back
   - a truncated message is not valid
   - TXT record bytes of the properties
   - 2001:db8::7
   - service_type_name: instance and subtype forms
   - five malformed service types are refused (… were)
   - the first instance registers the service (probing and announcing took … s)
   - the second instance's browser reports it added (… s after registration started)
   - an update of the TXT record reaches the browser
   - registering the same name from the second instance is refused
   - after unregistering, the browser reports it removed
   - and it no longer resolves

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-zeroconf 0.154.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-zeroconf-0.154.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-zeroconf 0.154.1-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/python3-zeroconf-0.154.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-zeroconf 0.154.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-zeroconf-0.154.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-zeroconf 0.154.1-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/python3-zeroconf-0.154.1-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.154.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-zeroconf=<version>`), sources in `ported/python3-zeroconf/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-zeroconf`; port one with `scripts/port-update python3-zeroconf`.

<details><summary>recipe.sh</summary>

```bash
# zeroconf: multicast DNS service discovery (mDNS/DNS-SD, RFC 6762/6763) in
# Python -- register services, browse for them, resolve names; synchronous
# (Zeroconf, ServiceBrowser) and asyncio (AsyncZeroconf) interfaces. The
# daemon counterpart is ports/avahi; this one needs no daemon.
# Built with its optional Cython extensions (the packet parser, cache and
# handlers: 18 modules), generated on the build machine and cross compiled
# like msgpack's (scripts/lib/pywheel.sh); the same modules stay in the
# package as Python sources.
# The build script falls back to a pure-Python package without a word when
# an extension does not compile: REQUIRE_CYTHON makes a missing Cython an
# error, and the build checks that the wheel holds the 18 modules.
VERSION=0.154.1
TARBALL=https://files.pythonhosted.org/packages/66/84/bfbf32f777495ff9d96aff380570cd1b38e05f8787c0d6d4cc6a144c2033/zeroconf-0.154.1.tar.gz
SHA256=2fca3578ef75cbb4d623b35679849b7dfbb2ed956910153039354d297e1910b9
DEPS="python3 python3-ifaddr"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-ifaddr"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv "setuptools>=77.0" "Cython>=3.0.8" "poetry-core>=2.1.0"; }
do_build() {
  rm -rf "$S/build"
  REQUIRE_CYTHON=1 CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV" qnx_py_wheel || return 1
  local n; n=$("$WS/hosttools/bin/python$QNX_PYV" -m zipfile -l "$B"/wheel/*.whl | grep -c '\.so')
  [ "$n" -eq 18 ] || { echo "zeroconf: $n of 18 extension modules in the wheel"; return 1; }
}
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
