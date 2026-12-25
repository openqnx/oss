# python3-langgraph 1.3.6

> Build stateful, multi-actor agent graphs: StateGraph, checkpoints, interrupts

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/9f/99/5017f6757974ebedb130f564814ce21e8daf083279e1ead445b707519eff/langgraph-1.3.6-py3-none-any.whl |
| SHA-256 | `08916aa216b6da82669f1e4d733633ab32248398696c43eb60a0148c175b03d7` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-langchain-core`](../python3-langchain-core/) [`python3-langgraph-checkpoint`](../python3-langgraph-checkpoint/) [`python3-langgraph-prebuilt`](../python3-langgraph-prebuilt/) [`python3-langgraph-sdk`](../python3-langgraph-sdk/) [`python3-pydantic`](../python3-pydantic/) [`python3-xxhash`](../python3-xxhash/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_langgraph`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-langgraph`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-langgraph`](https://openqnx.github.io/oss/package/x86_64/python3-langgraph.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-langgraph.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-langgraph` (dependencies come along); one version: `apk add python3-langgraph=<version>` | `apk del python3-langgraph` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-langgraph` (dependencies first) | `oss-get remove python3-langgraph` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-langgraph && /usr/local/bin/qnx-port-tests/test_python3_langgraph    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-langgraph qnx-test-python3-langgraph
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-langgraph.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-langgraph.list
rm var/lib/manual/python3-langgraph.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-langgraph` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (53 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 python3-langchain-core python3-langgraph-checkpoint python3-langgraph-prebuilt python3-langgraph-sdk python3-pydantic python3-xxhash
```

<details><summary>Full build chain (53)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-annotated-types`](../python3-annotated-types/) [`python3-anyio`](../python3-anyio/) [`python3-certifi`](../python3-certifi/) [`python3-distro`](../python3-distro/) [`python3-h11`](../python3-h11/) [`python3-httpcore`](../python3-httpcore/) [`python3-httpcore2`](../python3-httpcore2/) [`python3-httpx`](../python3-httpx/) [`python3-httpx2`](../python3-httpx2/) [`python3-idna`](../python3-idna/) [`python3-jsonpatch`](../python3-jsonpatch/) [`python3-jsonpointer`](../python3-jsonpointer/) [`python3-langchain-core`](../python3-langchain-core/) [`python3-langchain-protocol`](../python3-langchain-protocol/) [`python3-langgraph-checkpoint`](../python3-langgraph-checkpoint/) [`python3-langgraph-prebuilt`](../python3-langgraph-prebuilt/) [`python3-langgraph-sdk`](../python3-langgraph-sdk/) [`python3-langsmith`](../python3-langsmith/) [`python3-maturin`](../python3-maturin/) [`python3-meteorjson`](../python3-meteorjson/) [`python3-ormsgpack`](../python3-ormsgpack/) [`python3-packaging`](../python3-packaging/) [`python3-pydantic`](../python3-pydantic/) [`python3-pydantic-core`](../python3-pydantic-core/) [`python3-pyyaml`](../python3-pyyaml/) [`python3-requests`](../python3-requests/) [`python3-requests-toolbelt`](../python3-requests-toolbelt/) [`python3-sniffio`](../python3-sniffio/) [`python3-tenacity`](../python3-tenacity/) [`python3-truststore`](../python3-truststore/) [`python3-typing-extensions`](../python3-typing-extensions/) [`python3-typing-inspection`](../python3-typing-inspection/) [`python3-uuid-utils`](../python3-uuid-utils/) [`python3-websockets`](../python3-websockets/) [`python3-xxhash`](../python3-xxhash/) [`python3-zstandard`](../python3-zstandard/) [`readline`](../readline/) [`rust`](../rust/) [`sqlite`](../sqlite/) [`xxhash`](../xxhash/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/9f/99/5017f6757974ebedb130f564814ce21e8daf083279e1ead445b707519eff/langgraph-1.3.6-py3-none-any.whl
mkdir -p dist src/python3-langgraph
curl -fL -o dist/$(basename $URL) $URL
echo "08916aa216b6da82669f1e4d733633ab32248398696c43eb60a0148c175b03d7  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-langgraph --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-langgraph; B=build/$QNX_ARCH/python3-langgraph; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() { qnx_py_install_pure; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- langgraph: low-level orchestration of stateful agents -- StateGraph with typed state and reducers, conditional edges, Send fan-out, the Pregel runtime with checkpointing per thread, time travel through the state history, human-in-the-loop interrupt()/Command(resume=), streaming modes and subgraphs. Pure Python: the published wheel is platform independent, so it is installed as released (see scripts/lib/pywheel.sh).
- Python modules are imported, not linked: what they need is named here.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-langgraph`.

### 5. What it installs

85 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-langgraph` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-langgraph
ls dists/8.0/*/ | grep '^python3-langgraph-'
```

This writes `python3-langgraph-<ver>-r0.tar.gz` (run time) and `python3-langgraph-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-langgraph
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-langgraph-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-langgraph-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_langgraph`](../../tests/src/) links python3-langgraph the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-langgraph`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-langgraph
/usr/local/bin/qnx-port-tests/test_python3_langgraph
```

```
== python3-langgraph ==
  ok   ...
PASS python3-langgraph
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_langgraph` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_langgraph`](../../tests/src/) -- a program linked against python3-langgraph the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - log
   - get_state from the in-memory checkpointer
   - state history: … checkpoints
   - inc2
   - stream_mode=updates: node by node …
   - draw_mermaid
   - Hello! QNX here.
   - draft
   - approved
   - Send fans out to parallel tasks: …

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-langgraph 1.3.5-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/python3-langgraph-1.3.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-langgraph 1.3.6-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-langgraph-1.3.6-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-langgraph 1.3.5-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/python3-langgraph-1.3.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-langgraph 1.3.6-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/python3-langgraph-1.3.6-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.3.6**. Kept from earlier: `1.3.5` ([recipe and patches](versions/1.3.5/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-langgraph=<version>`), sources in `ported/python3-langgraph/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-langgraph`; port one with `scripts/port-update python3-langgraph`.

<details><summary>recipe.sh</summary>

```bash
# langgraph: low-level orchestration of stateful agents -- StateGraph with
# typed state and reducers, conditional edges, Send fan-out, the Pregel
# runtime with checkpointing per thread, time travel through the state
# history, human-in-the-loop interrupt()/Command(resume=), streaming modes
# and subgraphs.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.3.6
TARBALL=https://files.pythonhosted.org/packages/9f/99/5017f6757974ebedb130f564814ce21e8daf083279e1ead445b707519eff/langgraph-1.3.6-py3-none-any.whl
SHA256=08916aa216b6da82669f1e4d733633ab32248398696c43eb60a0148c175b03d7
DEPS="python3 python3-langchain-core python3-langgraph-checkpoint python3-langgraph-prebuilt python3-langgraph-sdk python3-pydantic python3-xxhash"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-langchain-core python3-langgraph-checkpoint python3-langgraph-prebuilt python3-langgraph-sdk python3-pydantic python3-xxhash"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
