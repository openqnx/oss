# sqlite-vec 0.1.9

> Vector search SQLite extension: vec0 virtual tables (KNN, metadata, partition keys) and vector SQL functions

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/asg017/sqlite-vec.git (tag `v0.1.9`) |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`sqlite`](../sqlite/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_sqlite_vec`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `sqlite-vec` (programs, shared libraries, run-time data) and `sqlite-vec-dev` (headers, pkg-config/CMake files, static libraries; needs `sqlite-vec`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`sqlite-vec`](https://openqnx.github.io/oss/package/x86_64/sqlite-vec.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sqlite-vec.html)) · [`sqlite-vec-dev`](https://openqnx.github.io/oss/package/x86_64/sqlite-vec-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sqlite-vec-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add sqlite-vec` (dependencies come along); one version: `apk add sqlite-vec=<version>` | `apk del sqlite-vec` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install sqlite-vec` (dependencies first) | `oss-get remove sqlite-vec` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`sqlite-vec-dev` the same way, by its own name (`apk add sqlite-vec-dev`, `oss-get install sqlite-vec-dev`, by hand with its own file and list `sqlite-vec-dev.list`); remove it before `sqlite-vec`, which it needs.

```sh
# on the QNX target, as root
apk add sqlite-vec sqlite-vec-dev
apk add qnx-test-sqlite-vec && /usr/local/bin/qnx-port-tests/test_sqlite_vec    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del sqlite-vec sqlite-vec-dev qnx-test-sqlite-vec
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/sqlite-vec.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/sqlite-vec.list
rm var/lib/manual/sqlite-vec.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild sqlite-vec` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild sqlite
```

<details><summary>Full build chain (2)</summary>

[`sqlite`](../sqlite/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v0.1.9 --recurse-submodules --shallow-submodules \
    https://github.com/asg017/sqlite-vec.git src/sqlite-vec
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/sqlite-vec < ports/sqlite-vec/patches/0001-qnx-no-u-int-typedefs.patch
```

**[`0001-qnx-no-u-int-typedefs.patch`](patches/0001-qnx-no-u-int-typedefs.patch)** — Do not redefine uint8_t/uint16_t/uint64_t from u_int*_t on QNX.

> Outside Windows, Emscripten, Cosmopolitan and WASI the source declares
> "typedef u_int8_t uint8_t;" (and the 16- and 64-bit forms). The u_int*_t
> names are BSD types that glibc's <sys/types.h> happens to provide; QNX's
> <sys/types.h> has none of them (only the io-sock and driver headers do),
> so the file stopped with "unknown type name 'u_int8_t'". The fixed-width
> types already come from <stdint.h>, which the file includes first, so on
> QNX the typedefs are simply left out.
>
> ---

Touches: `sqlite-vec.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/sqlite-vec; B=build/$QNX_ARCH/sqlite-vec; mkdir -p $B
```

```bash
do_configure() {
  sed -e "s/\${VERSION}/$VERSION/" -e "s/\${DATE}//" -e "s/\${SOURCE}/$REF/" \
      -e "s/\${VERSION_MAJOR}/${VERSION%%.*}/" -e "s/\${VERSION_MINOR}/$(echo "$VERSION" | cut -d. -f2)/" \
      -e "s/\${VERSION_PATCH}/$(echo "$VERSION" | cut -d. -f3)/" "$S/sqlite-vec.h.tmpl" > "$B/sqlite-vec.h"
}
```

```bash
do_build() {
  cd "$B" || return 1
  local CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET"
  local CF="-O2 -fPIC -D_QNX_SOURCE -I$B -I$STAGE_SYSROOT$PREFIX/include $QNX_PREFIX_MAP_FLAGS"
  $CC $CF -shared -o vec0.so "$S/sqlite-vec.c" -lm || return 1
  $CC $CF -DSQLITE_CORE -DSQLITE_VEC_STATIC -c "$S/sqlite-vec.c" -o vec.o || return 1
  rm -f libsqlite_vec0.a && "$QNX_HOST/usr/bin/nto${QNX_CPU}-ar" rcs libsqlite_vec0.a vec.o
}
```

```bash
do_install() {
  install -d "$STAGE$PREFIX/lib" "$STAGE$PREFIX/include"
  install -m755 "$B/vec0.so" "$STAGE$PREFIX/lib/vec0.so" &&
  install -m644 "$B/libsqlite_vec0.a" "$STAGE$PREFIX/lib/" &&
  install -m644 "$B/sqlite-vec.h" "$STAGE$PREFIX/include/"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- sqlite-vec: vector search for SQLite -- the vec0 virtual table (KNN queries with "embedding MATCH ? AND k = N", L2 / cosine / L1 distance, float32, int8 and bit vectors, metadata columns, partition keys and auxiliary columns) and the vector SQL functions (vec_f32, vec_int8, vec_bit, vec_distance_*, vec_normalize, vec_slice, vec_quantize_*, vec_each, ...). Upstream builds with a Makefile that picks the host compiler and asks git for the commit; the source is one C file, so it is compiled here directly, as the Makefile's "loadable" and "static" targets do: - lib/vec0.so, the loadable extension (sqlite3_load_extension(db, ".../vec0", NULL) or ".load vec0" in the sqlite3 shell); it is a module, not a library to link against, so it has no soname, as upstream's; - lib/libsqlite_vec0.a with include/sqlite-vec.h, for programs that link it into themselves (-DSQLITE_CORE, sqlite3_vec_init() registered with sqlite3_auto_extension()) against ports/sqlite's libsqlite3.so.8. sqlite-vec.h is made from sqlite-vec.h.tmpl as the Makefile does with envsubst; SQLITE_VEC_SOURCE (the git commit) is the tag's. No SIMD: upstream enables its AVX and NEON kernels only for macOS builds (Linux packages are built without them); the portable C kernels are used.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH sqlite-vec`.

### 5. What it installs

3 files under `/usr/local`: 1 shared-library entries, 1 headers.

```
/usr/local/lib/vec0.so
```

The complete list is `stage/<arch>/.manifest/sqlite-vec` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa sqlite-vec
ls dists/8.0/*/ | grep '^sqlite-vec-'
```

This writes `sqlite-vec-<ver>-r0.tar.gz` (run time) and `sqlite-vec-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add sqlite-vec
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/sqlite-vec-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/sqlite-vec-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_sqlite_vec`](../../tests/src/) links sqlite-vec the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-sqlite-vec`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-sqlite-vec
/usr/local/bin/qnx-port-tests/test_sqlite_vec
```

```
== sqlite-vec ==
  ok   ...
PASS sqlite-vec
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_sqlite_vec` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_sqlite_vec`](../../tests/src/) -- a program linked against sqlite-vec the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - sqlite3_vec_init registered as an auto extension
   - open an in-memory database
   - vec_version() and SQLITE_VEC_VERSION are v0.1.9
   - vec_length('[1,2,3]') = 3
   - L2 distance of (0,0) and (3,4) is 5
   - L1 distance of (1,2) and (4,6) is 7
   - cosine distance: orthogonal 1, parallel 0
   - vec_to_json prints float32 elements with %f
   - vec_add and vec_sub element by element
   - vec_normalize('[3,4]') = (0.6, 0.8)
   - vec_slice(v, 1, 3) takes elements 1 and 2
   - a float32 vector is little-endian IEEE 754, 4 bytes per element
   - binary quantization: positive elements set bits 0,2,4,6 -> 0x55
   - Hamming distance of FF and 0F is 4
   - int8 vectors: distance and JSON
   - vec_type names the element type
   - vec_each yields every element
   - distance of vectors of different length is an error
   - malformed JSON vector is an error ('[1,x]', no '[')
   - KNN k=2 for (0.9,0): rows 2 then 1
   - nearest distance is 0.1
   - a stored vector reads back
   - cosine KNN order 1,3,2,4
   - cosine distance of the opposite vector is 1 + 1/|q|
   - metadata filter category = 'b'
   - ... and 4 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sqlite-vec 0.1.9-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/sqlite-vec-0.1.9-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sqlite-vec 0.1.9-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/sqlite-vec-0.1.9-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.1.9**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add sqlite-vec=<version>`), sources in `ported/sqlite-vec/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates sqlite-vec`; port one with `scripts/port-update sqlite-vec`.

<details><summary>recipe.sh</summary>

```bash
# sqlite-vec: vector search for SQLite -- the vec0 virtual table (KNN
# queries with "embedding MATCH ? AND k = N", L2 / cosine / L1 distance,
# float32, int8 and bit vectors, metadata columns, partition keys and
# auxiliary columns) and the vector SQL functions (vec_f32, vec_int8,
# vec_bit, vec_distance_*, vec_normalize, vec_slice, vec_quantize_*,
# vec_each, ...).
# Upstream builds with a Makefile that picks the host compiler and asks git
# for the commit; the source is one C file, so it is compiled here
# directly, as the Makefile's "loadable" and "static" targets do:
#  - lib/vec0.so, the loadable extension (sqlite3_load_extension(db,
#    ".../vec0", NULL) or ".load vec0" in the sqlite3 shell); it is a
#    module, not a library to link against, so it has no soname, as
#    upstream's;
#  - lib/libsqlite_vec0.a with include/sqlite-vec.h, for programs that link
#    it into themselves (-DSQLITE_CORE, sqlite3_vec_init() registered with
#    sqlite3_auto_extension()) against ports/sqlite's libsqlite3.so.8.
# sqlite-vec.h is made from sqlite-vec.h.tmpl as the Makefile does with
# envsubst; SQLITE_VEC_SOURCE (the git commit) is the tag's.
# No SIMD: upstream enables its AVX and NEON kernels only for macOS builds
# (Linux packages are built without them); the portable C kernels are used.
VERSION=0.1.9; GIT=https://github.com/asg017/sqlite-vec.git; REF=v0.1.9
DEPS="sqlite"
BUILDSYS=custom
do_configure() {
  sed -e "s/\${VERSION}/$VERSION/" -e "s/\${DATE}//" -e "s/\${SOURCE}/$REF/" \
      -e "s/\${VERSION_MAJOR}/${VERSION%%.*}/" -e "s/\${VERSION_MINOR}/$(echo "$VERSION" | cut -d. -f2)/" \
      -e "s/\${VERSION_PATCH}/$(echo "$VERSION" | cut -d. -f3)/" "$S/sqlite-vec.h.tmpl" > "$B/sqlite-vec.h"
}
do_build() {
  cd "$B" || return 1
  local CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET"
  local CF="-O2 -fPIC -D_QNX_SOURCE -I$B -I$STAGE_SYSROOT$PREFIX/include $QNX_PREFIX_MAP_FLAGS"
  $CC $CF -shared -o vec0.so "$S/sqlite-vec.c" -lm || return 1
  $CC $CF -DSQLITE_CORE -DSQLITE_VEC_STATIC -c "$S/sqlite-vec.c" -o vec.o || return 1
  rm -f libsqlite_vec0.a && "$QNX_HOST/usr/bin/nto${QNX_CPU}-ar" rcs libsqlite_vec0.a vec.o
}
do_install() {
  install -d "$STAGE$PREFIX/lib" "$STAGE$PREFIX/include"
  install -m755 "$B/vec0.so" "$STAGE$PREFIX/lib/vec0.so" &&
  install -m644 "$B/libsqlite_vec0.a" "$STAGE$PREFIX/lib/" &&
  install -m644 "$B/sqlite-vec.h" "$STAGE$PREFIX/include/"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
