# python3-hypothesis 6.184.3

> Property-based testing library for Python

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/HypothesisWorks/hypothesis.git (tag `v6.184.3`) |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-sortedcontainers`](../python3-sortedcontainers/) [`python3-maturin`](../python3-maturin/) [`rust`](../rust/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_hypothesis`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-hypothesis`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-hypothesis`](https://openqnx.github.io/oss/package/x86_64/python3-hypothesis.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-hypothesis.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-hypothesis` (dependencies come along); one version: `apk add python3-hypothesis=<version>` | `apk del python3-hypothesis` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-hypothesis` (dependencies first) | `oss-get remove python3-hypothesis` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-hypothesis && /usr/local/bin/qnx-port-tests/test_python3_hypothesis    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-hypothesis qnx-test-python3-hypothesis
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-hypothesis.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-hypothesis.list
rm var/lib/manual/python3-hypothesis.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-hypothesis` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (18 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 python3-sortedcontainers python3-maturin rust
```

<details><summary>Full build chain (18)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-maturin`](../python3-maturin/) [`python3-sortedcontainers`](../python3-sortedcontainers/) [`readline`](../readline/) [`rust`](../rust/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v6.184.3 --recurse-submodules --shallow-submodules \
    https://github.com/HypothesisWorks/hypothesis.git src/python3-hypothesis
```

The project lives in the `hypothesis/` subdirectory of the repository.

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

More QNX changes, outside the main source tree:

- [`crate-patches/`](crate-patches/) — 1 patches for Rust crates the build uses, each applied to the released crate at the version Cargo.lock pins

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-hypothesis/hypothesis; B=build/$QNX_ARCH/python3-hypothesis; mkdir -p $B
```

```bash
do_patch() { qnx_pyrust_crates "$SRCROOT/hypothesis/rust"; }
```

```bash
do_configure() { qnx_py_venv; }
```

```bash
do_build() { qnx_maturin_wheel; }
```

```bash
do_install() {
  qnx_py_install && qnx_py_scripts "$B"/wheel/*.whl || return 1
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/hypothesis/"_native*.so >/dev/null
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Hypothesis: property-based testing for Python -- a test states a property that must hold for all inputs of a described kind (strategies: integers, text, lists, dates, composed and recursive data, ...), Hypothesis generates the inputs, and reduces a failing one to a minimal example. Also rule-based state machine tests (hypothesis.stateful) and a pytest plugin (found by pytest through its entry point). From 6.156.1 on, Hypothesis has a compiled core (hypothesis._native: its float and geometry helpers in Rust, PyO3) and publishes platform wheels only, no source distribution. The source is therefore the release tag of its repository, where hypothesis/ is the Python package: a maturin project (python-source src/, the crate in rust/), built for the QNX target like python3-rpds-py (scripts/lib/pyrust.sh). Not in the package: the web page of the HypoFuzz dashboard (hypothesis/extra/hypofuzz/frontend/dist), which upstream's wheels carry built from frontend/ with npm and the repository does not keep. "hypothesis fuzz", which serves it, needs packages that are not ports here (hypercorn, trio, libcst, black, psutil, watchdog). Its console script, "hypothesis" (hypothesis write/fuzz/codemod), is written as a launcher in bin/ (qnx_py_scripts); it needs the optional click package and says so when click is not installed.
- Python modules are imported, not linked: what they need is named here.
- libc held at 0.2.191 (the lock has 0.2.186), target-lexicon at 0.13.6 with crate-patches/ (the lock has 0.13.5; see scripts/lib/pyrust.sh). The crate declares rust-version 1.91 (ports/rust is 1.100).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-hypothesis`.

### 5. What it installs

144 files under `/usr/local`, 1 programs.

```
/usr/local/bin/hypothesis
```

The complete list is `stage/<arch>/.manifest/python3-hypothesis` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-hypothesis
ls dists/8.0/*/ | grep '^python3-hypothesis-'
```

This writes `python3-hypothesis-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-hypothesis
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-hypothesis-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-hypothesis-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_hypothesis`](../../tests/src/) links python3-hypothesis the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-hypothesis`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-hypothesis
/usr/local/bin/qnx-port-tests/test_python3_hypothesis
```

```
== python3-hypothesis ==
  ok   ...
PASS python3-hypothesis
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_hypothesis` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_hypothesis`](../../tests/src/) -- a program linked against python3-hypothesis the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - the hypothesis command asks for the click package
   - hypothesis 6.184.3
   - hypothesis._native is an extension module of the installation (…), version …
   - cathetus: (5, 3) -> 4, a side longer than the hypotenuse -> NaN, (inf, 1) -> inf
   - next_up/next_down: the neighbours of 1.0, and 0.0 after -0.0
   - float_to_int/int_to_float: the bit patterns of 1.0 (64 and 32 bit) and 2.0
   - float_of: 0.1 rounded to 32 bits is …
   - float_to_int(1e300, 32) raises OverflowError
   - a true property ran on … generated pairs (max_examples=100)
   - the pairs vary: … different, negative and large values among them
   - derandomize: a second run generates the same examples
   - a false property fails with the minimal counterexample
   - find: the smallest integer above 100 is 101
   - find: the simplest list with a sum of at least 10 is [10]
   - find: the simplest text of 3 characters is '000'
   - find: the simplest list with a duplicate is [0, 0]
   - find: NoSuchExample when no value satisfies the condition
   - @example(777) runs before the … generated examples
   - assume(): only the … pairs that satisfy it reach the test body
   - dict
   - from_regex: … different strings, all matching (e.g. …)
   - a state machine that agrees with its model passes (… steps run)
   - a planted bug is found, with the steps that reach it (… lines)
   - installed as a distribution, with its pytest plugin entry point

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-hypothesis 6.155.7-r0 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/python3-hypothesis-6.155.7-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-hypothesis 6.179.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-hypothesis-6.179.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-hypothesis 6.179.0-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/python3-hypothesis-6.179.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-hypothesis 6.184.3-r0 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/python3-hypothesis-6.184.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-hypothesis 6.155.7-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/x86_64/python3-hypothesis-6.155.7-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-hypothesis 6.179.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-hypothesis-6.179.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-hypothesis 6.179.0-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/python3-hypothesis-6.179.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-hypothesis 6.184.3-r0 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/python3-hypothesis-6.184.3-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **6.184.3**. Kept from earlier: `6.155.7` ([recipe and patches](versions/6.155.7/)), `6.179.0` ([recipe and patches](versions/6.179.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-hypothesis=<version>`), sources in `ported/python3-hypothesis/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-hypothesis`; port one with `scripts/port-update python3-hypothesis`.

<details><summary>recipe.sh</summary>

```bash
# Hypothesis: property-based testing for Python -- a test states a property
# that must hold for all inputs of a described kind (strategies: integers,
# text, lists, dates, composed and recursive data, ...), Hypothesis
# generates the inputs, and reduces a failing one to a minimal example.
# Also rule-based state machine tests (hypothesis.stateful) and a pytest
# plugin (found by pytest through its entry point).
# From 6.156.1 on, Hypothesis has a compiled core (hypothesis._native: its
# float and geometry helpers in Rust, PyO3) and publishes platform wheels
# only, no source distribution. The source is therefore the release tag of
# its repository, where hypothesis/ is the Python package: a maturin
# project (python-source src/, the crate in rust/), built for the QNX target
# like python3-rpds-py (scripts/lib/pyrust.sh).
# Not in the package: the web page of the HypoFuzz dashboard
# (hypothesis/extra/hypofuzz/frontend/dist), which upstream's wheels carry
# built from frontend/ with npm and the repository does not keep.
# "hypothesis fuzz", which serves it, needs packages that are not ports here
# (hypercorn, trio, libcst, black, psutil, watchdog).
# Its console script, "hypothesis" (hypothesis write/fuzz/codemod), is
# written as a launcher in bin/ (qnx_py_scripts); it needs the optional
# click package and says so when click is not installed.
VERSION=6.184.3; GIT=https://github.com/HypothesisWorks/hypothesis.git; REF=v6.184.3
SUBDIR=hypothesis
DEPS="python3 python3-sortedcontainers python3-maturin rust"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-sortedcontainers"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc held at 0.2.191 (the lock has 0.2.186), target-lexicon at 0.13.6
# with crate-patches/ (the lock has 0.13.5; see scripts/lib/pyrust.sh).
# The crate declares rust-version 1.91 (ports/rust is 1.100).
PYRUST_CRATES="libc|0.2.191|- target-lexicon|0.13.6|8c447be3a2abfa84b2d91680c56600bd6b2873866de27b36ec911be705e291da"
do_patch() { qnx_pyrust_crates "$SRCROOT/hypothesis/rust"; }
do_configure() { qnx_py_venv; }
do_build() { qnx_maturin_wheel; }
do_install() {
  qnx_py_install && qnx_py_scripts "$B"/wheel/*.whl || return 1
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/hypothesis/"_native*.so >/dev/null
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
