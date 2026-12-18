# python3-sentencepiece 0.2.1

> Python module of the SentencePiece text tokenizer (encode, decode, train)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/15/15/2e7a025fc62d764b151ae6d0f2a92f8081755ebe8d4a64099accc6f77ba6/sentencepiece-0.2.1.tar.gz |
| SHA-256 | `8138cec27c2f2282f4a34d9a016e3374cd40e5c6e9cb335063db66a0a3b71fad` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`sentencepiece`](../sentencepiece/) |
| Run-time dependencies | [`sentencepiece`](../sentencepiece/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_sentencepiece`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-sentencepiece`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-sentencepiece`](https://openqnx.github.io/oss/package/x86_64/python3-sentencepiece.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-sentencepiece.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-sentencepiece` (dependencies come along); one version: `apk add python3-sentencepiece=<version>` | `apk del python3-sentencepiece` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-sentencepiece` (dependencies first) | `oss-get remove python3-sentencepiece` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-sentencepiece && /usr/local/bin/qnx-port-tests/test_python3_sentencepiece    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-sentencepiece qnx-test-python3-sentencepiece
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-sentencepiece.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-sentencepiece.list
rm var/lib/manual/python3-sentencepiece.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-sentencepiece` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild python3 sentencepiece
```

<details><summary>Full build chain (18)</summary>

[`abseil`](../abseil/) [`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`protobuf`](../protobuf/) [`python3`](../python3/) [`readline`](../readline/) [`sentencepiece`](../sentencepiece/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/15/15/2e7a025fc62d764b151ae6d0f2a92f8081755ebe8d4a64099accc6f77ba6/sentencepiece-0.2.1.tar.gz
mkdir -p dist src/python3-sentencepiece
curl -fL -o dist/$(basename $URL) $URL
echo "8138cec27c2f2282f4a34d9a016e3374cd40e5c6e9cb335063db66a0a3b71fad  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-sentencepiece --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-sentencepiece; B=build/$QNX_ARCH/python3-sentencepiece; mkdir -p $B
```

```bash
do_configure() {
  qnx_py_venv "setuptools>=61" || return 1
  pkg-config --exists sentencepiece || { echo "sentencepiece.pc not found: build ports/sentencepiece first"; return 1; }
}
```

```bash
do_build() {
  rm -rf "$S/build"
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV" \
  CXXFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV" \
  LDCXXSHARED="q++ -V${QCC_TARGET}_cxx -shared" qnx_py_wheel
}
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- sentencepiece (Python): the Python module of the SentencePiece tokenizer -- SentencePieceProcessor (encode text to pieces or ids, decode, sampling, n-best) and SentencePieceTrainer (train BPE, unigram, char and word models), the same code as the spm_* tools. The version of ports/sentencepiece: the extension module (_sentencepiece, a SWIG wrapper that the source distribution carries generated) is linked against that port's shared libraries, libsentencepiece and libsentencepiece_train, which setup.py finds through pkg-config. The two are updated together. Built as a wheel with the target's compiler and the staged Python headers (scripts/lib/pywheel.sh), like the other extension modules.
- The module loads libsentencepiece and libsentencepiece_train.
- When pkg-config does not find sentencepiece, setup.py builds the copy of the C++ sources it carries, for the build machine: stop here instead.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-sentencepiece`.

### 5. What it installs

15 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-sentencepiece` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-sentencepiece
ls dists/8.0/*/ | grep '^python3-sentencepiece-'
```

This writes `python3-sentencepiece-<ver>-r0.tar.gz` (run time) and `python3-sentencepiece-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-sentencepiece
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-sentencepiece-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-sentencepiece-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_sentencepiece`](../../tests/src/) links python3-sentencepiece the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-sentencepiece`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-sentencepiece
/usr/local/bin/qnx-port-tests/test_python3_sentencepiece
```

```
== python3-sentencepiece ==
  ok   ...
PASS python3-sentencepiece
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_sentencepiece` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_sentencepiece`](../../tests/src/) -- a program linked against python3-sentencepiece the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - sentencepiece 0.2.1
   - a BPE model trained from an iterator of 40 sentences (… bytes)
   - 64 pieces
   - <unk> <s> </s> are 0 1 2
   - ick
   - ids …
   - pieces and ids map to each other
   - decode from ids and from pieces
   - round trip: \"…\" -> … ids -> \"…\"
   - a brown fox
   - add_bos and add_eos: …
   - the model serialized again encodes alike
   - training to files: m.model and m.vocab
   - the model file encodes like the first; m.vocab lists the 64 pieces

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-sentencepiece 0.2.1-r0 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/python3-sentencepiece-0.2.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-sentencepiece 0.2.1-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/x86_64/python3-sentencepiece-0.2.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.2.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-sentencepiece=<version>`), sources in `ported/python3-sentencepiece/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-sentencepiece`; port one with `scripts/port-update python3-sentencepiece`.

<details><summary>recipe.sh</summary>

```bash
# sentencepiece (Python): the Python module of the SentencePiece tokenizer
# -- SentencePieceProcessor (encode text to pieces or ids, decode, sampling,
# n-best) and SentencePieceTrainer (train BPE, unigram, char and word
# models), the same code as the spm_* tools.
# The version of ports/sentencepiece: the extension module (_sentencepiece,
# a SWIG wrapper that the source distribution carries generated) is linked
# against that port's shared libraries, libsentencepiece and
# libsentencepiece_train, which setup.py finds through pkg-config. The two
# are updated together.
# Built as a wheel with the target's compiler and the staged Python headers
# (scripts/lib/pywheel.sh), like the other extension modules.
VERSION=0.2.1
TARBALL=https://files.pythonhosted.org/packages/15/15/2e7a025fc62d764b151ae6d0f2a92f8081755ebe8d4a64099accc6f77ba6/sentencepiece-0.2.1.tar.gz
SHA256=8138cec27c2f2282f4a34d9a016e3374cd40e5c6e9cb335063db66a0a3b71fad
DEPS="python3 sentencepiece"
# The module loads libsentencepiece and libsentencepiece_train.
RUNTIME_DEPS="python3 sentencepiece"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# When pkg-config does not find sentencepiece, setup.py builds the copy of
# the C++ sources it carries, for the build machine: stop here instead.
do_configure() {
  qnx_py_venv "setuptools>=61" || return 1
  pkg-config --exists sentencepiece || { echo "sentencepiece.pc not found: build ports/sentencepiece first"; return 1; }
}
do_build() {
  rm -rf "$S/build"
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV" \
  CXXFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV" \
  LDCXXSHARED="q++ -V${QCC_TARGET}_cxx -shared" qnx_py_wheel
}
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
