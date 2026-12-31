# python3-rpds-py 2026.12.2

> Persistent immutable data structures for Python (HashTrieMap, List, ...), in Rust

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/df/04/a77c9b884034402146cfca306ee4d350f2d42551f21a4b8a31a51755f740/rpds_py-2026.12.2.tar.gz |
| SHA-256 | `25ef24f80492d603a231817ccbbb31c89807cc871b4cc092f326eb16d2682f81` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-maturin`](../python3-maturin/) [`rust`](../rust/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_rpds_py`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-rpds-py`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-rpds-py`](https://openqnx.github.io/oss/package/x86_64/python3-rpds-py.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-rpds-py.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-rpds-py` (dependencies come along); one version: `apk add python3-rpds-py=<version>` | `apk del python3-rpds-py` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-rpds-py` (dependencies first) | `oss-get remove python3-rpds-py` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-rpds-py && /usr/local/bin/qnx-port-tests/test_python3_rpds_py    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-rpds-py qnx-test-python3-rpds-py
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-rpds-py.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-rpds-py.list
rm var/lib/manual/python3-rpds-py.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-rpds-py` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (17 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 python3-maturin rust
```

<details><summary>Full build chain (17)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-maturin`](../python3-maturin/) [`readline`](../readline/) [`rust`](../rust/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/df/04/a77c9b884034402146cfca306ee4d350f2d42551f21a4b8a31a51755f740/rpds_py-2026.12.2.tar.gz
mkdir -p dist src/python3-rpds-py
curl -fL -o dist/$(basename $URL) $URL
echo "25ef24f80492d603a231817ccbbb31c89807cc871b4cc092f326eb16d2682f81  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-rpds-py --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

More QNX changes, outside the main source tree:

- [`crate-patches/`](crate-patches/) — 1 patches for Rust crates the build uses, each applied to the released crate at the version Cargo.lock pins

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-rpds-py; B=build/$QNX_ARCH/python3-rpds-py; mkdir -p $B
```

```bash
do_patch() { qnx_pyrust_crates "$SRCROOT"; }
```

```bash
do_configure() { qnx_py_venv; }
```

```bash
do_build() { qnx_maturin_wheel; }
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- rpds-py (module rpds): persistent (immutable, structurally shared) data structures from the Rust rpds crate -- HashTrieMap, HashTrieSet, List, Queue and Stack. Used by referencing and jsonschema for their registries. A PyO3 extension module built with maturin for the QNX target (scripts/lib/pyrust.sh); Cargo.lock in the source distribution pins the crates.
- libc held at 0.2.191 (the lock has 0.2.177), target-lexicon at 0.13.6 with crate-patches/ (the lock has 0.13.3; see scripts/lib/pyrust.sh). pyo3 0.30, rpds 1.2 and archery 1.2 need Rust 1.85 at most (ports/rust is 1.100).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-rpds-py`.

### 5. What it installs

8 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-rpds-py` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-rpds-py
ls dists/8.0/*/ | grep '^python3-rpds-py-'
```

This writes `python3-rpds-py-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-rpds-py
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-rpds-py-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-rpds-py-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_rpds_py`](../../tests/src/) links python3-rpds-py the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-rpds-py`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-rpds-py
/usr/local/bin/qnx-port-tests/test_python3_rpds_py
```

```
== python3-rpds-py ==
  ok   ...
PASS python3-rpds-py
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_rpds_py` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_rpds_py`](../../tests/src/) -- a program linked against python3-rpds-py the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - rpds.rpds is the compiled extension module
   - len, item access, get with default, in
   - remove of a missing key raises KeyError
   - discard, update with a mapping and keywords
   - fromkeys
   - 20000 inserts: length and the sum of the values
   - two keys with the same hash stay apart
   - pickle round trip
   - insert/remove give new sets
   - union, intersection, difference, symmetric difference
   - equality, hash, discard, subset
   - List: push_front, first, rest, drop_first
   - List: reversed, equality, len
   - Queue: enqueue at the back, peek and dequeue at the front
   - Queue.is_empty()
   - Stack: push, peek and pop at the top

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-rpds-py 2026.9.1-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/python3-rpds-py-2026.9.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-rpds-py 2026.9.1-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/python3-rpds-py-2026.9.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-rpds-py 2026.9.1-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-rpds-py-2026.9.1-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-rpds-py 2026.12.2-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-rpds-py-2026.12.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-rpds-py 2026.12.2-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/python3-rpds-py-2026.12.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-rpds-py 2026.9.1-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/python3-rpds-py-2026.9.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-rpds-py 2026.9.1-r1 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/python3-rpds-py-2026.9.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-rpds-py 2026.9.1-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/python3-rpds-py-2026.9.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-rpds-py 2026.12.2-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-rpds-py-2026.12.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-rpds-py 2026.12.2-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/python3-rpds-py-2026.12.2-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2026.12.2**. Kept from earlier: `2026.9.1` ([recipe and patches](versions/2026.9.1/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-rpds-py=<version>`), sources in `ported/python3-rpds-py/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-rpds-py`; port one with `scripts/port-update python3-rpds-py`.

<details><summary>recipe.sh</summary>

```bash
# rpds-py (module rpds): persistent (immutable, structurally shared) data
# structures from the Rust rpds crate -- HashTrieMap, HashTrieSet, List,
# Queue and Stack. Used by referencing and jsonschema for their registries.
# A PyO3 extension module built with maturin for the QNX target
# (scripts/lib/pyrust.sh); Cargo.lock in the source distribution pins the
# crates.
VERSION=2026.12.2
TARBALL=https://files.pythonhosted.org/packages/df/04/a77c9b884034402146cfca306ee4d350f2d42551f21a4b8a31a51755f740/rpds_py-2026.12.2.tar.gz
SHA256=25ef24f80492d603a231817ccbbb31c89807cc871b4cc092f326eb16d2682f81
DEPS="python3 python3-maturin rust"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc held at 0.2.191 (the lock has 0.2.177), target-lexicon at 0.13.6
# with crate-patches/ (the lock has 0.13.3; see scripts/lib/pyrust.sh).
# pyo3 0.30, rpds 1.2 and archery 1.2 need Rust 1.85 at most (ports/rust
# is 1.100).
PYRUST_CRATES="libc|0.2.191|- target-lexicon|0.13.6|8c447be3a2abfa84b2d91680c56600bd6b2873866de27b36ec911be705e291da"
do_fetch() { qnx_py_fetch_sdist; }
do_patch() { qnx_pyrust_crates "$SRCROOT"; }
do_configure() { qnx_py_venv; }
do_build() { qnx_maturin_wheel; }
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
