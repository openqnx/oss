# python3-z3-solver 5.5.0

> Python API of the Z3 theorem prover (on the system libz3)

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/Z3Prover/z3.git (tag `z3-5.5.0`) |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`z3`](../z3/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_z3_solver`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-z3-solver`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-z3-solver`](https://openqnx.github.io/oss/package/x86_64/python3-z3-solver.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-z3-solver.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-z3-solver` (dependencies come along); one version: `apk add python3-z3-solver=<version>` | `apk del python3-z3-solver` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-z3-solver` (dependencies first) | `oss-get remove python3-z3-solver` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-z3-solver && /usr/local/bin/qnx-port-tests/test_python3_z3_solver    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-z3-solver qnx-test-python3-z3-solver
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-z3-solver.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-z3-solver.list
rm var/lib/manual/python3-z3-solver.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-z3-solver` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild python3 z3
```

<details><summary>Full build chain (16)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`z3`](../z3/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b z3-5.5.0 --recurse-submodules --shallow-submodules \
    https://github.com/Z3Prover/z3.git src/python3-z3-solver
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-z3-solver; B=build/$QNX_ARCH/python3-z3-solver; mkdir -p $B
```

```bash
do_configure() {
  local sv
  sv=$(cat "$S/scripts/VERSION.txt") || return 1
  [ "$sv" = "$Z3_PY_VERSION" ] || { echo "the z3 tree is $sv, this recipe $Z3_PY_VERSION: update ports/z3 and this recipe together"; return 1; }
}
```

```bash
do_build() {
  local hostpy="$WS/hosttools/bin/python$QNX_PYV" h hs=()
  for h in $Z3_API_HEADERS; do hs+=( "$S/src/api/$h" ); done
  rm -rf "$B/py" && mkdir -p "$B/py/z3" || return 1
  "$hostpy" -E -s "$S/scripts/update_api.py" "${hs[@]}" --z3py-output-dir "$B/py" --z3py-soversion "$Z3_SOVERSION" || return 1
  "$hostpy" -E -s "$S/scripts/mk_consts_files.py" "${hs[@]}" --z3py-output-dir "$B/py" || return 1
  cp "$S"/src/api/python/z3/*.py "$B/py/z3/" || return 1
  grep -q "^_sover = '$Z3_SOVERSION'" "$B/py/z3/z3core.py" || { echo "z3core.py does not name libz3.so.$Z3_SOVERSION"; return 1; }
}
```

```bash
do_install() {
  local sp="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages" di
  di="$sp/z3_solver-$Z3_PY_VERSION.dist-info"
  rm -rf "$sp/z3" "$di" && mkdir -p "$sp/z3" "$di" || return 1
  cp "$B"/py/z3/*.py "$sp/z3/" || return 1
  printf 'Metadata-Version: 2.1\nName: z3-solver\nVersion: %s\nSummary: an efficient SMT solver library\nLicense: MIT\n' "$Z3_PY_VERSION" > "$di/METADATA"
  echo "qnxbuild" > "$di/INSTALLER"
  printf 'z3\n' > "$di/top_level.txt"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- z3-solver (Python): the Python API of the Z3 theorem prover (import z3) -- expressions, Solver/Optimize, quantifiers, bit-vectors, arrays, floating point, models -- a ctypes binding over libz3 from the z3 component. Same source tree, version and patches as ports/z3 (the VERSION/GIT/REF line must be the one of ports/z3/recipe.sh), as python3-opencv does with opencv: fetched here only when it is not there. Nothing is compiled: z3core.py and z3consts.py are generated from the API headers by Z3's own scripts with the build machine's Python, the rest of the package is copied. The package loads libz3.so.5.5 by soname from the system's library directory (ports/z3/patches/0001 makes QNX take the versioned name; the PyPI wheel would carry a copy of libz3 instead).
- The package loads libz3.so.5.5 with ctypes: no DT_NEEDED shows it.
- The same two generator commands src/api/python/CMakeLists.txt runs. -E -s, not -I: the generators import their helper module (mk_genfile_common) from scripts/, the script's own directory, which -I leaves out of sys.path.
- The package and a minimal dist-info, so that importlib.metadata and pip see z3-solver as installed (the name and version of the PyPI release).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-z3-solver`.

### 5. What it installs

14 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-z3-solver` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-z3-solver
ls dists/8.0/*/ | grep '^python3-z3-solver-'
```

This writes `python3-z3-solver-<ver>-r0.tar.gz` (run time) and `python3-z3-solver-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-z3-solver
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-z3-solver-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-z3-solver-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_z3_solver`](../../tests/src/) links python3-z3-solver the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-z3-solver`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-z3-solver
/usr/local/bin/qnx-port-tests/test_python3_z3_solver
```

```
== python3-z3-solver ==
  ok   ...
PASS python3-z3-solver
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_z3_solver` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_z3_solver`](../../tests/src/) -- a program linked against python3-z3-solver the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - library version 5.5 (…)
   - the binding loaded the system library by soname: …
   - package metadata names z3-solver 5.5.0.0
   - x + y = 10, x - y = 2 is sat
   - model x = 6, y = 4
   - x > 0 and x < 0 is unsat
   - push/pop: unsat inside the scope, sat after pop
   - 3r = 1 gives exactly 1/3
   - 1/4 + 1/4 simplifies to 1/2
   - 8-bit 0xff + 1 wraps to 0
   - 8-bit 3v = 1 -> v = 171
   - logical vs arithmetic shift right of 0x80
   - maximum of 2x + y is 7
   - at x = 3, y = 1
   - ForAll a, b > 0: a + b > 1 is valid (negation unsat)
   - uninterpreted function: f(a) != f(b) with a = b is unsat
   - arrays: Store then Select reads 42
   - Float32: fx + 1.0 = 3.5 has the one solution fx = 2.5
   - 0.0 / 0.0 is NaN
   - SMT-LIB 2 parse: 10 < q < 12 -> q = 11
   - a malformed SMT-LIB 2 string raises Z3Exception

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-z3-solver 5.5.0-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/python3-z3-solver-5.5.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-z3-solver 5.5.0-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/python3-z3-solver-5.5.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.5.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-z3-solver=<version>`), sources in `ported/python3-z3-solver/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-z3-solver`; port one with `scripts/port-update python3-z3-solver`.

<details><summary>recipe.sh</summary>

```bash
# z3-solver (Python): the Python API of the Z3 theorem prover (import z3) --
# expressions, Solver/Optimize, quantifiers, bit-vectors, arrays,
# floating point, models -- a ctypes binding over libz3 from the z3
# component. Same source tree, version and patches as ports/z3 (the
# VERSION/GIT/REF line must be the one of ports/z3/recipe.sh), as
# python3-opencv does with opencv: fetched here only when it is not there.
#
# Nothing is compiled: z3core.py and z3consts.py are generated from the
# API headers by Z3's own scripts with the build machine's Python, the rest
# of the package is copied. The package loads libz3.so.5.5 by soname from
# the system's library directory (ports/z3/patches/0001 makes QNX take the
# versioned name; the PyPI wheel would carry a copy of libz3 instead).
VERSION=5.5.0; GIT=https://github.com/Z3Prover/z3.git; REF=z3-5.5.0
SRCROOT="$SRC_DIR/z3"
do_fetch() {
  git clone -q --depth 1 --branch "$REF" "$GIT" "$SRCROOT" || return 1
  local p; for p in "$WS"/ports/z3/patches/*.patch; do
    echo "-- patch (z3) $(basename "$p")"; patch -p1 -d "$SRCROOT" < "$p" || { rm -rf "$SRCROOT"; return 1; }
  done
}
DEPS="python3 z3"
# The package loads libz3.so.5.5 with ctypes: no DT_NEEDED shows it.
RUNTIME_DEPS="python3 z3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"      # QNX_PYV
Z3_SOVERSION=5.5
Z3_PY_VERSION=5.5.0.0
Z3_API_HEADERS="z3_api.h z3_ast_containers.h z3_algebraic.h z3_polynomial.h z3_rcf.h z3_fixedpoint.h z3_optimization.h z3_fpa.h z3_spacer.h"
do_configure() {
  local sv
  sv=$(cat "$S/scripts/VERSION.txt") || return 1
  [ "$sv" = "$Z3_PY_VERSION" ] || { echo "the z3 tree is $sv, this recipe $Z3_PY_VERSION: update ports/z3 and this recipe together"; return 1; }
}
# The same two generator commands src/api/python/CMakeLists.txt runs.
# -E -s, not -I: the generators import their helper module
# (mk_genfile_common) from scripts/, the script's own directory, which -I
# leaves out of sys.path.
do_build() {
  local hostpy="$WS/hosttools/bin/python$QNX_PYV" h hs=()
  for h in $Z3_API_HEADERS; do hs+=( "$S/src/api/$h" ); done
  rm -rf "$B/py" && mkdir -p "$B/py/z3" || return 1
  "$hostpy" -E -s "$S/scripts/update_api.py" "${hs[@]}" --z3py-output-dir "$B/py" --z3py-soversion "$Z3_SOVERSION" || return 1
  "$hostpy" -E -s "$S/scripts/mk_consts_files.py" "${hs[@]}" --z3py-output-dir "$B/py" || return 1
  cp "$S"/src/api/python/z3/*.py "$B/py/z3/" || return 1
  grep -q "^_sover = '$Z3_SOVERSION'" "$B/py/z3/z3core.py" || { echo "z3core.py does not name libz3.so.$Z3_SOVERSION"; return 1; }
}
# The package and a minimal dist-info, so that importlib.metadata and pip
# see z3-solver as installed (the name and version of the PyPI release).
do_install() {
  local sp="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages" di
  di="$sp/z3_solver-$Z3_PY_VERSION.dist-info"
  rm -rf "$sp/z3" "$di" && mkdir -p "$sp/z3" "$di" || return 1
  cp "$B"/py/z3/*.py "$sp/z3/" || return 1
  printf 'Metadata-Version: 2.1\nName: z3-solver\nVersion: %s\nSummary: an efficient SMT solver library\nLicense: MIT\n' "$Z3_PY_VERSION" > "$di/METADATA"
  echo "qnxbuild" > "$di/INSTALLER"
  printf 'z3\n' > "$di/top_level.txt"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
