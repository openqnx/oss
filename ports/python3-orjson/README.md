# python3-orjson 3.13.0

> Fast, correct JSON library for Python (dataclasses, datetimes, numpy), in Rust

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/f2/72/380b97dc45bd162d23afe5194721ef678d9eac7cfaa549fe2873f7f0a518/orjson-3.13.0.tar.gz |
| SHA-256 | `d1de5eb04485110c5da4c657e49168995d55e076b1ce60f1a042e254f4186c4f` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`python3`](../python3/) [`python3-maturin`](../python3-maturin/) [`rust`](../rust/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_orjson`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-orjson`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-orjson`](https://openqnx.github.io/oss/package/x86_64/python3-orjson.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-orjson.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-orjson` (dependencies come along); one version: `apk add python3-orjson=<version>` | `apk del python3-orjson` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-orjson` (dependencies first) | `oss-get remove python3-orjson` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-orjson && /usr/local/bin/qnx-port-tests/test_python3_orjson    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-orjson qnx-test-python3-orjson
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-orjson.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-orjson.list
rm var/lib/manual/python3-orjson.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-orjson` performs exactly the same steps (2–5) in one command.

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
URL=https://files.pythonhosted.org/packages/f2/72/380b97dc45bd162d23afe5194721ef678d9eac7cfaa549fe2873f7f0a518/orjson-3.13.0.tar.gz
mkdir -p dist src/python3-orjson
curl -fL -o dist/$(basename $URL) $URL
echo "d1de5eb04485110c5da4c657e49168995d55e076b1ce60f1a042e254f4186c4f  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-orjson --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-orjson < ports/python3-orjson/patches/0001-avx512-by-target-arch.patch
```

**[`0001-avx512-by-target-arch.patch`](patches/0001-avx512-by-target-arch.patch)** — orjson: choose the AVX-512 string code by the target, not the build machine

> build.rs enables the "avx512" feature under #[cfg(target_arch = "x86_64")].
> In a build script that attribute describes the machine the script runs
> on, so a cross build for aarch64 on an x86_64 machine compiles the x86
> intrinsics ("unresolved import core::arch::x86_64", "the feature named
> avx512f is not valid for this target"). The script now asks cargo for the
> target (CARGO_CFG_TARGET_ARCH, CARGO_CFG_TARGET_OS).

Touches: `build.rs` · Upstream status: Pending

More QNX changes, outside the main source tree:

- [`crate-patches/`](crate-patches/) — 1 patches for Rust crates the build uses, each applied to the released crate at the version Cargo.lock pins

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-orjson; B=build/$QNX_ARCH/python3-orjson; mkdir -p $B
```

```bash
do_patch() {
  local d="$SRCROOT/include/cargo/target-lexicon-0.13.5" p
  [ -d "$d" ] || { echo "include/cargo/target-lexicon-0.13.5 missing"; return 1; }
  for p in "$RECIPE_DIR/$NAME/crate-patches"/target-lexicon-0.13.5-*.patch; do
    echo "-- crate patch $(basename "$p")"; patch -p1 --no-backup-if-mismatch -d "$d" < "$p" || return 1
  done
  python3 - "$d" <<'PY'
import hashlib, json, os, sys
d = sys.argv[1]; f = os.path.join(d, ".cargo-checksum.json")
c = json.load(open(f)); n = 0
for name, old in c["files"].items():
    new = hashlib.sha256(open(os.path.join(d, name), "rb").read()).hexdigest()
    if new != old: c["files"][name] = new; n += 1
json.dump(c, open(f, "w"), separators=(",", ":"))
print("-- .cargo-checksum.json: %d entries rewritten" % n)
PY
}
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

- orjson: a fast JSON library for Python -- dumps() to bytes and loads(), with native support for dataclasses, datetime, UUID, enum and numpy arrays, strict about RFC 8259. FastAPI and many others use it when it is installed. A Rust extension module (pyo3-ffi, with the yyjson parser in C compiled by the cc crate) built with maturin for the QNX target (scripts/lib/pyrust.sh); Cargo.lock in the source distribution pins the crates. Default features only: the "nightly" and "unwind" features are not used, and the AVX-512 string routines the build script enables on x86_64 are chosen at run time.
- libc held at 0.2.191 (the lock has 0.2.190), target-lexicon at 0.13.6 with crate-patches/ (the lock has 0.13.5; see scripts/lib/pyrust.sh). orjson 3.13 declares rust-version 1.95 (ports/rust is 1.100). orjson's source archive carries the crates it is built from (include/cargo, selected by .cargo/config.toml: no download), among them libc 0.2.190, which knows QNX 8 as target_os = "qnx", and target-lexicon 0.13.5, which does not: crate-patches/target-lexicon-0.13.5-qnx.patch is applied to that copy. cargo checks every file of such a crate against its .cargo-checksum.json, so the entries of the changed files are rewritten.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-orjson`.

### 5. What it installs

10 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-orjson` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-orjson
ls dists/8.0/*/ | grep '^python3-orjson-'
```

This writes `python3-orjson-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-orjson
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-orjson-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-orjson-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_orjson`](../../tests/src/) links python3-orjson the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-orjson`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-orjson
/usr/local/bin/qnx-port-tests/test_python3_orjson
```

```
== python3-orjson ==
  ok   ...
PASS python3-orjson
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_orjson` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_orjson`](../../tests/src/) -- a program linked against python3-orjson the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - orjson 3.13.0, the compiled extension module
   - 64-bit integer limits
   - floats in their shortest round-trip form
   - NaN and infinity become null
   - numbers are parsed exactly
   - string escapes; non-ASCII text stays UTF-8
   - \\u escapes with a surrogate pair
   - tuple, empty containers
   - datetime in RFC 3339; OPT_UTC_Z and OPT_OMIT_MICROSECONDS
   - naive datetime; OPT_NAIVE_UTC
   - a +09:00 offset
   - 07:08:09
   - UUID
   - blue
   - OPT_PASSTHROUGH_DATACLASS hands it to the default hook
   - OPT_INDENT_2
   - OPT_APPEND_NEWLINE
   - 2.5
   - the default hook serialises an unknown type
   - … invalid documents raise JSONDecodeError (… did)
   - JSONDecodeError is json's, with the position (…)
   - 100 nested arrays are read
   - a … byte document of 20000 objects: orjson and json read the same value back
   - and it serialises to the same bytes again
   - 5000 distinct keys

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-orjson 3.13.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-orjson-3.13.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-orjson 3.13.0-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/python3-orjson-3.13.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-orjson 3.13.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-orjson-3.13.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-orjson 3.13.0-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/python3-orjson-3.13.0-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.13.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-orjson=<version>`), sources in `ported/python3-orjson/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-orjson`; port one with `scripts/port-update python3-orjson`.

<details><summary>recipe.sh</summary>

```bash
# orjson: a fast JSON library for Python -- dumps() to bytes and loads(),
# with native support for dataclasses, datetime, UUID, enum and numpy
# arrays, strict about RFC 8259. FastAPI and many others use it when it is
# installed.
# A Rust extension module (pyo3-ffi, with the yyjson parser in C compiled by
# the cc crate) built with maturin for the QNX target (scripts/lib/pyrust.sh);
# Cargo.lock in the source distribution pins the crates. Default features
# only: the "nightly" and "unwind" features are not used, and the AVX-512
# string routines the build script enables on x86_64 are chosen at run time.
VERSION=3.13.0
TARBALL=https://files.pythonhosted.org/packages/f2/72/380b97dc45bd162d23afe5194721ef678d9eac7cfaa549fe2873f7f0a518/orjson-3.13.0.tar.gz
SHA256=d1de5eb04485110c5da4c657e49168995d55e076b1ce60f1a042e254f4186c4f
DEPS="python3 python3-maturin rust"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc held at 0.2.191 (the lock has 0.2.190), target-lexicon at 0.13.6
# with crate-patches/ (the lock has 0.13.5; see scripts/lib/pyrust.sh).
# orjson 3.13 declares rust-version 1.95 (ports/rust is 1.100).
# orjson's source archive carries the crates it is built from
# (include/cargo, selected by .cargo/config.toml: no download), among them
# libc 0.2.190, which knows QNX 8 as target_os = "qnx", and target-lexicon
# 0.13.5, which does not: crate-patches/target-lexicon-0.13.5-qnx.patch is
# applied to that copy. cargo checks every file of such a crate against its
# .cargo-checksum.json, so the entries of the changed files are rewritten.
do_fetch() { qnx_py_fetch_sdist; }
do_patch() {
  local d="$SRCROOT/include/cargo/target-lexicon-0.13.5" p
  [ -d "$d" ] || { echo "include/cargo/target-lexicon-0.13.5 missing"; return 1; }
  for p in "$RECIPE_DIR/$NAME/crate-patches"/target-lexicon-0.13.5-*.patch; do
    echo "-- crate patch $(basename "$p")"; patch -p1 --no-backup-if-mismatch -d "$d" < "$p" || return 1
  done
  python3 - "$d" <<'PY'
import hashlib, json, os, sys
d = sys.argv[1]; f = os.path.join(d, ".cargo-checksum.json")
c = json.load(open(f)); n = 0
for name, old in c["files"].items():
    new = hashlib.sha256(open(os.path.join(d, name), "rb").read()).hexdigest()
    if new != old: c["files"][name] = new; n += 1
json.dump(c, open(f, "w"), separators=(",", ":"))
print("-- .cargo-checksum.json: %d entries rewritten" % n)
PY
}
do_configure() { qnx_py_venv; }
do_build() { qnx_maturin_wheel; }
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
